import SwiftUI

public struct DSTextFieldAppearance: Sendable {
  public let text: DSAppearanceColor
  public let accessory: DSAppearanceColor
  public let placeholder: DSAppearanceColor
  public let label: DSAppearanceColor
  public let helper: DSAppearanceColor
  public let container: DSAppearanceColor
  public let borderedContainer: DSAppearanceColor
  public let indicator: DSAppearanceColor
  public let focusedIndicator: DSAppearanceColor
  public let error: DSAppearanceColor
  public let disabledContent: DSAppearanceColor
  public let disabledContainer: DSAppearanceColor
  public let disabledTintedIndicator: DSAppearanceColor
  public let disabledBorderedIndicator: DSAppearanceColor

  public init(
    text: some ShapeStyle,
    accessory: some ShapeStyle,
    placeholder: some ShapeStyle = .dsPlaceholder,
    label: some ShapeStyle,
    helper: some ShapeStyle,
    container: some ShapeStyle,
    borderedContainer: some ShapeStyle = .dsGroupedBackground.secondary,
    indicator: some ShapeStyle,
    focusedIndicator: some ShapeStyle,
    error: some ShapeStyle,
    disabledContent: some ShapeStyle = .dsLabel.tertiary,
    disabledContainer: some ShapeStyle = .dsFill.quaternary,
    disabledTintedIndicator: some ShapeStyle = .dsSeparator,
    disabledBorderedIndicator: some ShapeStyle = .dsSeparator
  ) {
    self.text = DSAppearanceColor(text)
    self.accessory = DSAppearanceColor(accessory)
    self.placeholder = DSAppearanceColor(placeholder)
    self.label = DSAppearanceColor(label)
    self.helper = DSAppearanceColor(helper)
    self.container = DSAppearanceColor(container)
    self.borderedContainer = DSAppearanceColor(borderedContainer)
    self.indicator = DSAppearanceColor(indicator)
    self.focusedIndicator = DSAppearanceColor(focusedIndicator)
    self.error = DSAppearanceColor(error)
    self.disabledContent = DSAppearanceColor(disabledContent)
    self.disabledContainer = DSAppearanceColor(disabledContainer)
    self.disabledTintedIndicator = DSAppearanceColor(disabledTintedIndicator)
    self.disabledBorderedIndicator = DSAppearanceColor(disabledBorderedIndicator)
  }

  public static let `default` = tinted(.dsAccent)

  public static func tinted(_ color: some ShapeStyle) -> Self {
    Self(
      text: .dsLabel,
      accessory: .dsLabel.secondary,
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

  func accessoryColor(isEnabled: Bool) -> DSAppearanceColor {
    isEnabled ? accessory : disabledContent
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
        return disabledTintedIndicator
      case .bordered:
        return disabledBorderedIndicator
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
