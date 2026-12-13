import SwiftUI

public extension DSColorTheme {
  var label: AnyShapeStyle {
    labelStyle.shapeStyle
  }

  var labelSecondary: AnyShapeStyle {
    labelSecondaryStyle.shapeStyle
  }

  var labelTertiary: AnyShapeStyle {
    labelTertiaryStyle.shapeStyle
  }

  var labelQuaternary: AnyShapeStyle {
    labelQuaternaryStyle.shapeStyle
  }

  var placeholder: AnyShapeStyle {
    placeholderStyle.shapeStyle
  }

  var link: AnyShapeStyle {
    linkStyle.shapeStyle
  }

  var background: AnyShapeStyle {
    backgroundStyle.shapeStyle
  }

  var backgroundSecondary: AnyShapeStyle {
    backgroundSecondaryStyle.shapeStyle
  }

  var backgroundTertiary: AnyShapeStyle {
    backgroundTertiaryStyle.shapeStyle
  }

  var fill: AnyShapeStyle {
    fillStyle.shapeStyle
  }

  var fillSecondary: AnyShapeStyle {
    fillSecondaryStyle.shapeStyle
  }

  var fillTertiary: AnyShapeStyle {
    fillTertiaryStyle.shapeStyle
  }

  var fillQuaternary: AnyShapeStyle {
    fillQuaternaryStyle.shapeStyle
  }

  var fillQuinary: AnyShapeStyle {
    fillQuinaryStyle.shapeStyle
  }

  var separator: AnyShapeStyle {
    separatorStyle.shapeStyle
  }

  var accent: Color {
    accentColors.color(for: .base)
  }

  var accentBackground: Color {
    accentColors.color(for: .background)
  }

  var accentLabel: Color {
    accentColors.color(for: .label)
  }

  var accentProminentLabel: Color {
    accentColors.color(for: .prominentLabel)
  }

  var secondaryAccent: Color {
    secondaryAccentColors.color(for: .base)
  }

  var secondaryAccentBackground: Color {
    secondaryAccentColors.color(for: .background)
  }

  var secondaryAccentLabel: Color {
    secondaryAccentColors.color(for: .label)
  }

  var secondaryAccentProminentLabel: Color {
    secondaryAccentColors.color(for: .prominentLabel)
  }

  var tertiaryAccent: Color {
    tertiaryAccentColors.color(for: .base)
  }

  var tertiaryAccentBackground: Color {
    tertiaryAccentColors.color(for: .background)
  }

  var tertiaryAccentLabel: Color {
    tertiaryAccentColors.color(for: .label)
  }

  var tertiaryAccentProminentLabel: Color {
    tertiaryAccentColors.color(for: .prominentLabel)
  }

  var error: Color {
    errorColors.color(for: .base)
  }

  var errorBackground: Color {
    errorColors.color(for: .background)
  }

  var errorLabel: Color {
    errorColors.color(for: .label)
  }

  var errorProminentLabel: Color {
    errorColors.color(for: .prominentLabel)
  }

  var success: Color {
    successColors.color(for: .base)
  }

  var successBackground: Color {
    successColors.color(for: .background)
  }

  var successLabel: Color {
    successColors.color(for: .label)
  }

  var successProminentLabel: Color {
    successColors.color(for: .prominentLabel)
  }

  var warning: Color {
    warningColors.color(for: .base)
  }

  var warningBackground: Color {
    warningColors.color(for: .background)
  }

  var warningLabel: Color {
    warningColors.color(for: .label)
  }

  var warningProminentLabel: Color {
    warningColors.color(for: .prominentLabel)
  }

  var info: Color {
    infoColors.color(for: .base)
  }

  var infoBackground: Color {
    infoColors.color(for: .background)
  }

  var infoLabel: Color {
    infoColors.color(for: .label)
  }

  var infoProminentLabel: Color {
    infoColors.color(for: .prominentLabel)
  }
}
