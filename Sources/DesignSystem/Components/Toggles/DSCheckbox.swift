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
  @Environment(\.isEnabled) private var isEnabled

  let state: DSCheckboxState
  let tint: AnyShapeStyle
  let mark: DSOnTintShapeStyle

  func makeBody(configuration: Configuration) -> some View {
    HStack(spacing: .spacingS) {
      DSCheckboxSymbol(state: state, tint: tint, mark: mark)
        .opacity(isEnabled ? 1 : .opacityDisabledControl)
        .accessibilityHidden(true)
      configuration.label
        .foregroundStyle(isEnabled ? AnyShapeStyle(.dsLabel) : AnyShapeStyle(.dsLabel.tertiary))
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .frame(minHeight: .controlSizeS)
    .contentShape(.rect)
    .dsFocusEffect(.rect(cornerRadius: .cornerRadiusS))
    .dsAnimation(.snappy, value: state)
  }
}
#endif

/// The mark is a hole in the symbol, so it stands out from any tint that stands out from the background, such as the
/// white accent of tvOS. A mark color is drawn only when the theme sets one or the tint is not a role. On visionOS it
/// is always drawn, because the hole would show the glass, whose gray is too close to the tint.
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
