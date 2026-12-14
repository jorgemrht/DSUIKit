import SwiftUI

public struct DSButtonAppearance: Sendable {
  public static let defaultDisabledForeground = DSAppearanceColor(.dsLabel.tertiary)
  public static let defaultDisabledBackground = DSAppearanceColor(.dsFill.quaternary)
  public static let defaultDisabledBorder = DSAppearanceColor(.dsSeparator)

  public let foreground: DSAppearanceColor
  public let pressedForeground: DSAppearanceColor?
  public let background: DSAppearanceColor?
  public let border: DSAppearanceColor?
  public let pressedOverlay: DSAppearanceColor
  public let pressedOverlayOpacity: Double
  public let disabledForeground: DSAppearanceColor
  public let disabledBackground: DSAppearanceColor?
  public let disabledBorder: DSAppearanceColor?

  public init(
    foreground: some ShapeStyle,
    background: any ShapeStyle?,
    pressedOverlay: some ShapeStyle,
    pressedForeground: any ShapeStyle? = nil,
    border: any ShapeStyle? = nil,
    pressedOverlayOpacity: Double = .opacityPressedOverlay,
    disabledForeground: some ShapeStyle = Self.defaultDisabledForeground,
    disabledBackground: any ShapeStyle? = Self.defaultDisabledBackground,
    disabledBorder: any ShapeStyle? = nil
  ) {
    self.foreground = DSAppearanceColor(foreground)
    self.pressedForeground = pressedForeground.map { DSAppearanceColor($0) }
    self.background = background.map { DSAppearanceColor($0) }
    self.border = border.map { DSAppearanceColor($0) }
    self.pressedOverlay = DSAppearanceColor(pressedOverlay)
    self.pressedOverlayOpacity = pressedOverlayOpacity
    self.disabledForeground = DSAppearanceColor(disabledForeground)
    self.disabledBackground = disabledBackground.map { DSAppearanceColor($0) }
    self.disabledBorder = disabledBorder.map { DSAppearanceColor($0) }
  }
}
