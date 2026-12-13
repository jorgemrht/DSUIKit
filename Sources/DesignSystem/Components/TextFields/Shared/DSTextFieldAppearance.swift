import SwiftUI

public struct DSTextFieldAppearance: Sendable {
  public let text: DSAppearanceColor
  public let prompt: DSAppearanceColor
  public let placeholder: DSAppearanceColor
  public let label: DSAppearanceColor
  public let helper: DSAppearanceColor
  public let container: DSAppearanceColor
  public let outlinedContainer: DSAppearanceColor
  public let indicator: DSAppearanceColor
  public let focusedIndicator: DSAppearanceColor
  public let error: DSAppearanceColor
  public let disabledContent: DSAppearanceColor
  public let disabledContainer: DSAppearanceColor
  public let disabledFilledIndicator: DSAppearanceColor
  public let disabledOutlinedIndicator: DSAppearanceColor

  public init(
    text: some ShapeStyle,
    prompt: some ShapeStyle,
    placeholder: some ShapeStyle = .dsPlaceholder,
    label: some ShapeStyle,
    helper: some ShapeStyle,
    container: some ShapeStyle,
    outlinedContainer: some ShapeStyle = .dsGroupedBackground.secondary,
    indicator: some ShapeStyle,
    focusedIndicator: some ShapeStyle,
    error: some ShapeStyle,
    disabledContent: some ShapeStyle = .dsLabel.tertiary,
    disabledContainer: some ShapeStyle = .dsFill.quaternary,
    disabledFilledIndicator: some ShapeStyle = .dsSeparator,
    disabledOutlinedIndicator: some ShapeStyle = .dsSeparator
  ) {
    self.text = DSAppearanceColor(text)
    self.prompt = DSAppearanceColor(prompt)
    self.placeholder = DSAppearanceColor(placeholder)
    self.label = DSAppearanceColor(label)
    self.helper = DSAppearanceColor(helper)
    self.container = DSAppearanceColor(container)
    self.outlinedContainer = DSAppearanceColor(outlinedContainer)
    self.indicator = DSAppearanceColor(indicator)
    self.focusedIndicator = DSAppearanceColor(focusedIndicator)
    self.error = DSAppearanceColor(error)
    self.disabledContent = DSAppearanceColor(disabledContent)
    self.disabledContainer = DSAppearanceColor(disabledContainer)
    self.disabledFilledIndicator = DSAppearanceColor(disabledFilledIndicator)
    self.disabledOutlinedIndicator = DSAppearanceColor(disabledOutlinedIndicator)
  }

  public static let standard = tinted(.dsAccent)

  public static func tinted(_ color: some ShapeStyle) -> Self {
    Self(
      text: .dsLabel,
      prompt: .dsLabel.secondary,
      label: .dsLabel.secondary,
      helper: .dsLabel.secondary,
      container: .dsFill.tertiary,
      indicator: .dsSeparator.opaque,
      focusedIndicator: color,
      error: .dsError
    )
  }

  func labelColor(state: DSTextFieldState, isEnabled: Bool) -> DSAppearanceColor {
    guard isEnabled else { return disabledContent }
    return state == .error ? error : label
  }

  func supportColor(state: DSTextFieldState, isEnabled: Bool) -> DSAppearanceColor {
    guard isEnabled else { return disabledContent }
    return state == .error ? error : helper
  }

  func contentColor(isEnabled: Bool) -> DSAppearanceColor {
    isEnabled ? text : disabledContent
  }

  func promptColor(isEnabled: Bool) -> DSAppearanceColor {
    isEnabled ? prompt : disabledContent
  }

  func placeholderColor(isEnabled: Bool) -> DSAppearanceColor {
    isEnabled ? placeholder : disabledContent
  }

  func containerColor(isEnabled: Bool) -> DSAppearanceColor {
    isEnabled ? container : disabledContainer
  }

  func outlineColor(
    state: DSTextFieldState,
    isEnabled: Bool,
    variant: DSTextFieldVariant
  ) -> DSAppearanceColor {
    guard isEnabled else {
      switch variant {
      case .plain:
        return .clear
      case .tinted, .underlined:
        return disabledFilledIndicator
      case .bordered:
        return disabledOutlinedIndicator
      }
    }

    switch state {
    case .normal:
      return indicator
    case .focused:
      return focusedIndicator
    case .error:
      return error
    }
  }
}
