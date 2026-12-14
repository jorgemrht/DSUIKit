import SwiftUI

public struct DSTextFieldAppearance: Sendable {
  public let text: DSAppearanceColor
  public let accessory: DSAppearanceColor
  public let placeholder: DSAppearanceColor
  public let label: DSAppearanceColor
  public let helper: DSAppearanceColor
  public let error: DSAppearanceColor
  public let disabledContent: DSAppearanceColor
  public let tint: DSAppearanceColor

  public init(
    text: some ShapeStyle = .dsLabel,
    accessory: some ShapeStyle = .dsLabel.secondary,
    placeholder: some ShapeStyle = .dsPlaceholder,
    label: some ShapeStyle = .dsLabel.secondary,
    helper: some ShapeStyle = .dsLabel.secondary,
    error: some ShapeStyle = .dsError,
    disabledContent: some ShapeStyle = .dsLabel.tertiary,
    tint: some ShapeStyle = .dsAccent
  ) {
    self.text = DSAppearanceColor(text)
    self.accessory = DSAppearanceColor(accessory)
    self.placeholder = DSAppearanceColor(placeholder)
    self.label = DSAppearanceColor(label)
    self.helper = DSAppearanceColor(helper)
    self.error = DSAppearanceColor(error)
    self.disabledContent = DSAppearanceColor(disabledContent)
    self.tint = DSAppearanceColor(tint)
  }

  public static let `default` = Self()

  public static func tinted(_ color: some ShapeStyle) -> Self {
    Self(tint: color)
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

  func tintColor(state: DSTextFieldState) -> DSAppearanceColor {
    state == .error ? error : tint
  }
}
