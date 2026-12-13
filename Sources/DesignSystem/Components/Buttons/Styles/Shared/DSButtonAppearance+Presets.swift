import SwiftUI

public extension DSButtonAppearance {
  static let primary: DSButtonAppearance = filled(.dsAccent, foreground: .dsAccent.prominentLabel)
  static let secondary: DSButtonAppearance = filled(.dsFill.tertiary, foreground: .dsAccent)
  static let bordered: DSButtonAppearance = outlined(.dsAccent)
  static let tertiary: DSButtonAppearance = text(.dsAccent)
  static let plain: DSButtonAppearance = plain(.dsLabel.secondary)
  static let primaryContainer: DSButtonAppearance = container(.dsAccent.background, foreground: .dsAccent.label)
  static let secondaryContainer: DSButtonAppearance = container(
    .dsSecondaryAccent.background,
    foreground: .dsSecondaryAccent.label
  )
  static let tertiaryContainer: DSButtonAppearance = container(
    .dsTertiaryAccent.background,
    foreground: .dsTertiaryAccent.label
  )

  static let destructivePrimary: DSButtonAppearance = filled(.dsError, foreground: .dsError.prominentLabel)
  static let destructiveSecondary: DSButtonAppearance = filled(.dsError.background, foreground: .dsError)
  static let destructiveBordered: DSButtonAppearance = outlined(.dsError, border: .dsError)
  static let destructiveTertiary: DSButtonAppearance = text(.dsError)

  static func filled(_ background: some ShapeStyle, foreground: some ShapeStyle) -> DSButtonAppearance {
    DSButtonAppearance(
      foreground: foreground,
      background: background,
      pressedOverlay: foreground
    )
  }

  static func outlined(_ color: some ShapeStyle, border: some ShapeStyle = .dsSeparator.opaque) -> DSButtonAppearance {
    DSButtonAppearance(
      foreground: color,
      background: nil,
      border: border,
      pressedOverlay: color,
      disabledBackground: nil,
      disabledBorder: disabledBorder
    )
  }

  static func text(_ color: some ShapeStyle) -> DSButtonAppearance {
    DSButtonAppearance(
      foreground: color,
      pressedForeground: DSAppearanceColor(color, opacity: .opacityPressedContent),
      background: nil,
      pressedOverlay: Color.clear,
      pressedOverlayOpacity: 0,
      disabledBackground: nil
    )
  }

  static func plain(_ color: some ShapeStyle) -> DSButtonAppearance {
    DSButtonAppearance(
      foreground: color,
      background: nil,
      pressedOverlay: color,
      disabledBackground: nil
    )
  }

  static func container(_ background: some ShapeStyle, foreground: some ShapeStyle) -> DSButtonAppearance {
    filled(background, foreground: foreground)
  }
}

extension DSButtonAppearance {
  static let destructivePlain: DSButtonAppearance = plain(.dsError)
  static let glassDestructivePrimary: DSButtonAppearance = glass(.dsError)
  static let glassPlain: DSButtonAppearance = plain(.dsLabel)
  static let glassBordered: DSButtonAppearance = plain(.dsAccent)
  static let glassPrimary: DSButtonAppearance = glass(.dsAccent)
  static let glassSecondaryAccent: DSButtonAppearance = glass(.dsSecondaryAccent)
  static let glassTertiaryAccent: DSButtonAppearance = glass(.dsTertiaryAccent)

  private static func glass(_ tint: DSColorFamilyShapeStyle) -> DSButtonAppearance {
    DSButtonAppearance(
      foreground: tint.prominentLabel,
      background: tint,
      pressedOverlay: tint.prominentLabel,
      disabledBackground: nil
    )
  }
}
