import SwiftUI

public struct DSColorTheme: Sendable {
  var labelStyle: DSThemeStyle
  var labelSecondaryStyle: DSThemeStyle
  var labelTertiaryStyle: DSThemeStyle
  var labelQuaternaryStyle: DSThemeStyle
  var placeholderStyle: DSThemeStyle
  var linkStyle: DSThemeStyle
  var backgroundStyle: DSThemeStyle
  var backgroundSecondaryStyle: DSThemeStyle
  var backgroundTertiaryStyle: DSThemeStyle
  public let groupedBackground: Color
  public let groupedBackgroundSecondary: Color
  var fillStyle: DSThemeStyle
  var fillSecondaryStyle: DSThemeStyle
  var fillTertiaryStyle: DSThemeStyle
  var fillQuaternaryStyle: DSThemeStyle
  var fillQuinaryStyle: DSThemeStyle
  var separatorStyle: DSThemeStyle
  public let separatorOpaque: Color
  var accentColors: DSColorFamilyColors
  var secondaryAccentColors: DSColorFamilyColors
  var tertiaryAccentColors: DSColorFamilyColors
  var errorColors: DSColorFamilyColors
  var successColors: DSColorFamilyColors
  var warningColors: DSColorFamilyColors
  var infoColors: DSColorFamilyColors
  public let inverseBackground: Color
  public let inverseLabel: Color
  public let inverseAccent: Color
  public let dimming: Color
  public let shadow: Color

  public init(
    label: Color? = nil,
    labelSecondary: Color? = nil,
    labelTertiary: Color? = nil,
    labelQuaternary: Color? = nil,
    placeholder: Color? = nil,
    link: Color? = nil,
    background: Color? = nil,
    backgroundSecondary: Color? = nil,
    backgroundTertiary: Color? = nil,
    groupedBackground: Color? = nil,
    groupedBackgroundSecondary: Color? = nil,
    fill: Color? = nil,
    fillSecondary: Color? = nil,
    fillTertiary: Color? = nil,
    fillQuaternary: Color? = nil,
    fillQuinary: Color? = nil,
    separator: Color? = nil,
    separatorOpaque: Color? = nil,
    accent: Color? = nil,
    accentBackground: Color? = nil,
    accentLabel: Color? = nil,
    accentProminentLabel: Color? = nil,
    secondaryAccent: Color? = nil,
    secondaryAccentBackground: Color? = nil,
    secondaryAccentLabel: Color? = nil,
    secondaryAccentProminentLabel: Color? = nil,
    tertiaryAccent: Color? = nil,
    tertiaryAccentBackground: Color? = nil,
    tertiaryAccentLabel: Color? = nil,
    tertiaryAccentProminentLabel: Color? = nil,
    error: Color? = nil,
    errorBackground: Color? = nil,
    errorLabel: Color? = nil,
    errorProminentLabel: Color? = nil,
    success: Color? = nil,
    successBackground: Color? = nil,
    successLabel: Color? = nil,
    successProminentLabel: Color? = nil,
    warning: Color? = nil,
    warningBackground: Color? = nil,
    warningLabel: Color? = nil,
    warningProminentLabel: Color? = nil,
    info: Color? = nil,
    infoBackground: Color? = nil,
    infoLabel: Color? = nil,
    infoProminentLabel: Color? = nil,
    inverseBackground: Color? = nil,
    inverseLabel: Color? = nil,
    inverseAccent: Color? = nil,
    dimming: Color? = nil,
    shadow: Color? = nil
  ) {
    labelStyle = DSThemeStyle(label, default: .primary)
    labelSecondaryStyle = DSThemeStyle(labelSecondary, default: .secondary)
    labelTertiaryStyle = DSThemeStyle(labelTertiary, default: .tertiary)
    labelQuaternaryStyle = DSThemeStyle(labelQuaternary, default: .quaternary)
    placeholderStyle = DSThemeStyle(placeholder, default: .placeholder)
    linkStyle = DSThemeStyle(link, default: .link)
    backgroundStyle = DSThemeStyle(background, default: .background)
    backgroundSecondaryStyle = DSThemeStyle(backgroundSecondary, default: .backgroundSecondary)
    backgroundTertiaryStyle = DSThemeStyle(backgroundTertiary, default: .backgroundTertiary)
    self.groupedBackground = groupedBackground ?? DSLibraryColor.groupedBackground
    self.groupedBackgroundSecondary = groupedBackgroundSecondary ?? DSLibraryColor.groupedBackgroundSecondary
    fillStyle = DSThemeStyle(fill, default: .fill)
    fillSecondaryStyle = DSThemeStyle(fillSecondary, default: .fillSecondary)
    fillTertiaryStyle = DSThemeStyle(fillTertiary, default: .fillTertiary)
    fillQuaternaryStyle = DSThemeStyle(fillQuaternary, default: .fillQuaternary)
    fillQuinaryStyle = DSThemeStyle(fillQuinary, default: .fillQuinary)
    separatorStyle = DSThemeStyle(separator, default: .separator)
    self.separatorOpaque = separatorOpaque ?? DSLibraryColor.separatorOpaque
    accentColors = DSColorFamilyColors(
      customBase: accent,
      defaultBase: DSLibraryColor.accent,
      background: accentBackground,
      label: accentLabel,
      prominentLabel: accentProminentLabel
    )
    secondaryAccentColors = DSColorFamilyColors(
      customBase: secondaryAccent,
      defaultBase: DSLibraryColor.accent,
      background: secondaryAccentBackground,
      label: secondaryAccentLabel,
      prominentLabel: secondaryAccentProminentLabel
    )
    tertiaryAccentColors = DSColorFamilyColors(
      customBase: tertiaryAccent,
      defaultBase: DSLibraryColor.accent,
      background: tertiaryAccentBackground,
      label: tertiaryAccentLabel,
      prominentLabel: tertiaryAccentProminentLabel
    )
    errorColors = DSColorFamilyColors(
      customBase: error,
      defaultBase: .red,
      background: errorBackground,
      label: errorLabel,
      prominentLabel: errorProminentLabel
    )
    successColors = DSColorFamilyColors(
      customBase: success,
      defaultBase: .green,
      background: successBackground,
      label: successLabel,
      prominentLabel: successProminentLabel
    )
    warningColors = DSColorFamilyColors(
      customBase: warning,
      defaultBase: .orange,
      background: warningBackground,
      label: warningLabel,
      prominentLabel: warningProminentLabel
    )
    infoColors = DSColorFamilyColors(
      customBase: info,
      defaultBase: .blue,
      background: infoBackground,
      label: infoLabel,
      prominentLabel: infoProminentLabel
    )
    self.inverseBackground = inverseBackground ?? DSLibraryColor.inverseBackground
    self.inverseLabel = inverseLabel ?? DSLibraryColor.inverseLabel
    self.inverseAccent = inverseAccent ?? DSLibraryColor.inverseAccent
    self.dimming = dimming ?? DSLibraryColor.dimming
    self.shadow = shadow ?? DSLibraryColor.shadow
  }

  public static let `default` = Self()
}
