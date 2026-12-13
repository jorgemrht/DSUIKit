import SwiftUI

public struct DSButtonAppearance: Sendable {
  public static let disabledForeground = DSAppearanceColor(.dsLabel.tertiary)
  public static let disabledBackground = DSAppearanceColor(.dsFill.quaternary)
  public static let disabledBorder = DSAppearanceColor(.dsSeparator)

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
    pressedForeground: any ShapeStyle? = nil,
    background: any ShapeStyle?,
    border: any ShapeStyle? = nil,
    pressedOverlay: some ShapeStyle,
    pressedOverlayOpacity: Double = .opacityPressedOverlay,
    disabledForeground: some ShapeStyle = Self.disabledForeground,
    disabledBackground: any ShapeStyle? = Self.disabledBackground,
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
