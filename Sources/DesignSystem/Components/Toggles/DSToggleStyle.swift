import SwiftUI

public struct DSToggleStyle: ToggleStyle {
  let variant: DSToggleVariant
  let tint: AnyShapeStyle?
  let mark: DSOnTintShapeStyle

  public func makeBody(configuration: Configuration) -> some View {
    switch variant {
    case .switch:
      Toggle(configuration)
        #if os(watchOS)
        .toggleStyle(.automatic)
        #else
        .toggleStyle(.switch)
        #endif
        .dsRestoresEnvironment(tint == nil)
        .tint(tint)
        .dsSavesEnvironment()
    case .checkbox:
      #if os(macOS)
      Toggle(configuration)
        .toggleStyle(.checkbox)
        .tint(tint)
      #else
      Button {
        configuration.isOn.toggle()
      } label: {
        configuration.label
      }
      .buttonStyle(DSCheckboxButtonStyle(
        state: DSCheckboxState(isOn: configuration.isOn, isMixed: configuration.isMixed),
        tint: tint ?? AnyShapeStyle(.dsAccent),
        mark: mark
      ))
      .accessibilityLabel { _ in configuration.label }
      .accessibilityAddTraits(.isToggle)
      #endif
    }
  }
}

enum DSToggleVariant: CaseIterable {
  case `switch`
  case checkbox
}

public extension ToggleStyle where Self == DSToggleStyle {
  static var dsSwitch: Self {
    .dsSwitch()
  }

  static func dsSwitch(tint: some ShapeStyle = DSAutomaticShapeStyle()) -> Self {
    .init(variant: .switch, tint: DSTint(tint)?.style, mark: .init(tint: tint))
  }

  static var dsCheckbox: Self {
    .dsCheckbox()
  }

  static func dsCheckbox(tint: some ShapeStyle = .dsAccent) -> Self {
    .init(variant: .checkbox, tint: AnyShapeStyle(tint), mark: .init(tint: tint))
  }
}

#if DEBUG
#Preview("Toggles") {
  @Previewable @State var isOn = true
  @Previewable @State var isChecked = false
  @Previewable @State var channels = [true, false]

  DSThemePreview {
    VStack(alignment: .leading, spacing: .spacingS) {
      Toggle(isOn: $isOn) { Text(verbatim: "Notifications") }
        .toggleStyle(.dsSwitch)
      Toggle(isOn: $isOn) { Text(verbatim: "Tinted") }
        .toggleStyle(.dsSwitch(tint: .dsInfo))
      Toggle(isOn: $isChecked) { Text(verbatim: "Accept the terms") }
        .toggleStyle(.dsCheckbox)
      Toggle(sources: $channels, isOn: \.self) { Text(verbatim: "All notifications") }
        .toggleStyle(.dsCheckbox)
      Toggle(isOn: .constant(true)) { Text(verbatim: "Disabled") }
        .toggleStyle(.dsSwitch)
        .disabled(true)
    }
  }
}
#endif
