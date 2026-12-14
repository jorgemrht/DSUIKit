import SwiftUI

public extension DSButtonAppearance {
  static let primary: DSButtonAppearance = filled(.dsAccent, foreground: .dsAccent.prominentLabel)
  static let secondary: DSButtonAppearance = filled(.dsFill.tertiary, foreground: .dsAccent)
  static let bordered: DSButtonAppearance = bordered(.dsAccent)
  static let tertiary: DSButtonAppearance = text(.dsAccent)
  static let plain: DSButtonAppearance = plain(.dsLabel.secondary)
  static let primaryContainer: DSButtonAppearance = filled(.dsAccent.background, foreground: .dsAccent.label)
  static let secondaryContainer: DSButtonAppearance = filled(
    .dsSecondaryAccent.background,
    foreground: .dsSecondaryAccent.label
  )
  static let tertiaryContainer: DSButtonAppearance = filled(
    .dsTertiaryAccent.background,
    foreground: .dsTertiaryAccent.label
  )

  static let destructivePrimary: DSButtonAppearance = filled(.dsError, foreground: .dsError.prominentLabel)
  static let destructiveSecondary: DSButtonAppearance = filled(.dsError.background, foreground: .dsError)
  static let destructiveBordered: DSButtonAppearance = bordered(.dsError, border: .dsError)
  static let destructiveTertiary: DSButtonAppearance = text(.dsError)

  static func filled(_ background: some ShapeStyle, foreground: some ShapeStyle) -> DSButtonAppearance {
    DSButtonAppearance(
      foreground: foreground,
      background: background,
      pressedOverlay: .dsLabel,
      pressedOverlayOpacity: .opacityPressedFill
    )
  }

  static func bordered(_ color: some ShapeStyle, border: some ShapeStyle = .dsSeparator.opaque) -> DSButtonAppearance {
    DSButtonAppearance(
      foreground: color,
      background: nil,
      pressedOverlay: color,
      border: border,
      disabledBackground: nil,
      disabledBorder: defaultDisabledBorder
    )
  }

  static func text(_ color: some ShapeStyle) -> DSButtonAppearance {
    DSButtonAppearance(
      foreground: color,
      background: nil,
      pressedOverlay: Color.clear,
      pressedForeground: DSAppearanceColor(color, opacity: .opacityPressedContent),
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
}

extension DSButtonAppearance {
  static let destructivePlain: DSButtonAppearance = plain(.dsError)
  static let glassDestructivePrimary: DSButtonAppearance = glass(.dsError)
  static let glassPlain: DSButtonAppearance = plain(.dsLabel)
  static let glassTinted: DSButtonAppearance = plain(.dsAccent)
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
