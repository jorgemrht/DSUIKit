import SwiftUI

enum DSCheckboxState: CaseIterable {
  case off
  case on
  case mixed

  init(isOn: Bool, isMixed: Bool) {
    self = isMixed ? .mixed : isOn ? .on : .off
  }

  var symbol: DSSystemSymbol {
    switch self {
    case .off: .checkboxOff
    case .on: .checkboxOn
    case .mixed: .checkboxMixed
    }
  }
}

private extension DSSystemSymbol {
  static let checkboxOff = Self("square")
  static let checkboxOn = Self("checkmark.square.fill")
  static let checkboxMixed = Self("minus.square.fill")
}

#if !os(macOS)
struct DSCheckboxButtonStyle: ButtonStyle {
  let state: DSCheckboxState
  let tint: AnyShapeStyle
  let mark: DSOnTintShapeStyle

  func makeBody(configuration: Configuration) -> some View {
    DSCheckboxRow(state: state, tint: tint, mark: mark, isPressed: configuration.isPressed) {
      configuration.label
    }
  }
}

struct DSCheckboxRow<Label: View>: View {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.labelsVisibility) private var labelsVisibility

  let state: DSCheckboxState
  let tint: AnyShapeStyle
  let mark: DSOnTintShapeStyle
  let isPressed: Bool
  @ViewBuilder let label: Label

  var body: some View {
    HStack(spacing: .spacingS) {
      DSCheckboxSymbol(state: state, tint: tint, mark: mark)
        .opacity(isEnabled ? 1 : .opacityDisabledControl)
        .accessibilityHidden(true)
      if labelsVisibility != .hidden {
        label
          .foregroundStyle(isEnabled ? AnyShapeStyle(.dsLabel) : AnyShapeStyle(.dsLabel.tertiary))
          .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
    .opacity(isPressed ? .opacityPressedContent : 1)
    #if os(tvOS)
    .padding(.vertical, .spacingXS)
    .padding(.horizontal, .spacingM)
    #endif
    .frame(minWidth: .controlSizeS, minHeight: .controlSizeS)
    .contentShape(.rect)
    .dsFocusEffect(.rect(cornerRadius: .cornerRadiusS))
    .dsAnimation(.snappy, value: state)
  }
}
#endif

struct DSCheckboxSymbol: View {
  @Environment(\.dsTheme) private var theme

  let state: DSCheckboxState
  let tint: AnyShapeStyle
  let mark: DSOnTintShapeStyle

  var body: some View {
    Image(systemSymbol: state.symbol)
      .imageScale(.large)
      .symbolRenderingMode(drawsMark ? .palette : .monochrome)
      .foregroundStyle(primaryStyle, tint)
      .contentTransition(.symbolEffect(.replace))
  }

  private var drawsMark: Bool {
    #if os(visionOS)
    state != .off
    #else
    state != .off && mark.isSet(in: theme.colors)
    #endif
  }

  private var primaryStyle: AnyShapeStyle {
    guard state != .off else { return AnyShapeStyle(.dsLabel.secondary) }
    return drawsMark ? AnyShapeStyle(mark) : tint
  }
}
