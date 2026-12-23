import SwiftUI

public struct DSTextFieldAppearance: Sendable {
  public let text: DSAppearanceColor
  public let accessory: DSAppearanceColor
  public let placeholder: DSAppearanceColor
  public let title: DSAppearanceColor
  public let message: DSAppearanceColor
  public let error: DSAppearanceColor
  public let disabledContent: DSAppearanceColor
  public let tint: DSAppearanceColor

  public init(
    text: some ShapeStyle = .dsLabel,
    accessory: some ShapeStyle = .dsLabel.secondary,
    placeholder: some ShapeStyle = .dsPlaceholder,
    title: some ShapeStyle = .dsLabel.secondary,
    message: some ShapeStyle = .dsLabel.secondary,
    error: some ShapeStyle = .dsError,
    disabledContent: some ShapeStyle = .dsLabel.tertiary,
    tint: some ShapeStyle = .dsAccent
  ) {
    self.text = DSAppearanceColor(text)
    self.accessory = DSAppearanceColor(accessory)
    self.placeholder = DSAppearanceColor(placeholder)
    self.title = DSAppearanceColor(title)
    self.message = DSAppearanceColor(message)
    self.error = DSAppearanceColor(error)
    self.disabledContent = DSAppearanceColor(disabledContent)
    self.tint = DSAppearanceColor(tint)
  }

  public static let `default` = Self()

  public static func tinted(_ color: some ShapeStyle) -> Self {
    Self(tint: color)
  }

  func titleColor(state: DSTextFieldState, isEnabled: Bool) -> DSAppearanceColor {
    guard isEnabled else { return disabledContent }
    return state == .error ? errorText : title
  }

  func messageColor(state: DSTextFieldState, isEnabled: Bool) -> DSAppearanceColor {
    guard isEnabled else { return disabledContent }
    return state == .error ? errorText : message
  }

  private var errorText: DSAppearanceColor {
    #if os(visionOS)
    text
    #else
    error
    #endif
  }

  func accessoryColor(isEnabled: Bool) -> DSAppearanceColor {
    isEnabled ? accessory : disabledContent
  }

  func placeholderColor(isEnabled: Bool) -> DSAppearanceColor {
    isEnabled ? placeholder : disabledContent
  }

  func promptColor(isEnabled: Bool, in colors: DSColorTheme) -> DSAppearanceColor? {
    let color = placeholderColor(isEnabled: isEnabled)
    return color.isApple(isEnabled ? .placeholder : .labelTertiary, in: colors) ? nil : color
  }

  func contentColor(isEnabled: Bool, in colors: DSColorTheme) -> DSAppearanceColor? {
    #if os(macOS)
    if !isEnabled, disabledContent.isApple(.labelTertiary, in: colors) {
      return nil
    }
    #endif
    return isEnabled ? text : disabledContent
  }

  func tintColor(state: DSTextFieldState) -> DSAppearanceColor {
    state == .error ? error : tint
  }
}

private extension DSAppearanceColor {
  func isApple(_ role: DSColorRole, in colors: DSColorTheme) -> Bool {
    guard case .role(role) = value, opacity == 1, case .system = colors.themeStyle(for: role) else { return false }
    return true
  }
}
