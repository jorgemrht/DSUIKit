@testable import DSUIKit
import SwiftUI
import Testing

extension DSColorTheme {
  static func only(_ role: DSColorRole, _ color: Color) -> DSColorTheme {
    switch role {
    case .label: DSColorTheme(label: color)
    case .labelSecondary: DSColorTheme(labelSecondary: color)
    case .labelTertiary: DSColorTheme(labelTertiary: color)
    case .labelQuaternary: DSColorTheme(labelQuaternary: color)
    case .placeholder: DSColorTheme(placeholder: color)
    case .link: DSColorTheme(link: color)
    case .background: DSColorTheme(background: color)
    case .backgroundSecondary: DSColorTheme(backgroundSecondary: color)
    case .backgroundTertiary: DSColorTheme(backgroundTertiary: color)
    case .groupedBackground: DSColorTheme(groupedBackground: color)
    case .groupedBackgroundSecondary: DSColorTheme(groupedBackgroundSecondary: color)
    case .fill: DSColorTheme(fill: color)
    case .fillSecondary: DSColorTheme(fillSecondary: color)
    case .fillTertiary: DSColorTheme(fillTertiary: color)
    case .fillQuaternary: DSColorTheme(fillQuaternary: color)
    case .fillQuinary: DSColorTheme(fillQuinary: color)
    case .separator: DSColorTheme(separator: color)
    case .separatorOpaque: DSColorTheme(separatorOpaque: color)
    case .inverseBackground: DSColorTheme(inverseBackground: color)
    case .inverseLabel: DSColorTheme(inverseLabel: color)
    case .inverseAccent: DSColorTheme(inverseAccent: color)
    case .dimming: DSColorTheme(dimming: color)
    case .shadow: DSColorTheme(shadow: color)
    case .family(.accent, .base): DSColorTheme(accent: color)
    case .family(.accent, .background): DSColorTheme(accentBackground: color)
    case .family(.accent, .label): DSColorTheme(accentLabel: color)
    case .family(.accent, .prominentLabel): DSColorTheme(accentProminentLabel: color)
    case .family(.secondaryAccent, .base): DSColorTheme(secondaryAccent: color)
    case .family(.secondaryAccent, .background): DSColorTheme(secondaryAccentBackground: color)
    case .family(.secondaryAccent, .label): DSColorTheme(secondaryAccentLabel: color)
    case .family(.secondaryAccent, .prominentLabel): DSColorTheme(secondaryAccentProminentLabel: color)
    case .family(.tertiaryAccent, .base): DSColorTheme(tertiaryAccent: color)
    case .family(.tertiaryAccent, .background): DSColorTheme(tertiaryAccentBackground: color)
    case .family(.tertiaryAccent, .label): DSColorTheme(tertiaryAccentLabel: color)
    case .family(.tertiaryAccent, .prominentLabel): DSColorTheme(tertiaryAccentProminentLabel: color)
    case .family(.error, .base): DSColorTheme(error: color)
    case .family(.error, .background): DSColorTheme(errorBackground: color)
    case .family(.error, .label): DSColorTheme(errorLabel: color)
    case .family(.error, .prominentLabel): DSColorTheme(errorProminentLabel: color)
    case .family(.success, .base): DSColorTheme(success: color)
    case .family(.success, .background): DSColorTheme(successBackground: color)
    case .family(.success, .label): DSColorTheme(successLabel: color)
    case .family(.success, .prominentLabel): DSColorTheme(successProminentLabel: color)
    case .family(.warning, .base): DSColorTheme(warning: color)
    case .family(.warning, .background): DSColorTheme(warningBackground: color)
    case .family(.warning, .label): DSColorTheme(warningLabel: color)
    case .family(.warning, .prominentLabel): DSColorTheme(warningProminentLabel: color)
    case .family(.info, .base): DSColorTheme(info: color)
    case .family(.info, .background): DSColorTheme(infoBackground: color)
    case .family(.info, .label): DSColorTheme(infoLabel: color)
    case .family(.info, .prominentLabel): DSColorTheme(infoProminentLabel: color)
    }
  }
}

struct LibraryColorCase: CustomTestStringConvertible {
  let role: DSColorRole
  let asset: String
  let light: String
  let dark: String
  let increasedLight: String
  let increasedDark: String
  let opacity: Float
  let darkOpacity: Float
  var mac: (dark: String, increasedDark: String)?

  static let all = [
    Self(
      role: .groupedBackground,
      asset: "dsGroupedBackground",
      light: "F2F2F7",
      dark: "000000",
      increasedLight: "EBEBF0",
      increasedDark: "000000",
      opacity: 1,
      darkOpacity: 1,
      mac: (dark: "1E1E1E", increasedDark: "1E1E1E")
    ),
    Self(
      role: .groupedBackgroundSecondary,
      asset: "dsGroupedBackgroundSecondary",
      light: "FFFFFF",
      dark: "1C1C1E",
      increasedLight: "FFFFFF",
      increasedDark: "242426",
      opacity: 1,
      darkOpacity: 1,
      mac: (dark: "2C2C2E", increasedDark: "363638")
    ),
    Self(
      role: .separatorOpaque,
      asset: "dsSeparatorOpaque",
      light: "C6C6C8",
      dark: "38383A",
      increasedLight: "8E8E93",
      increasedDark: "7C7C80",
      opacity: 1,
      darkOpacity: 1
    ),
    Self(
      role: .family(.accent, .prominentLabel),
      asset: "dsProminentLabel",
      light: "FFFFFF",
      dark: "FFFFFF",
      increasedLight: "FFFFFF",
      increasedDark: "000000",
      opacity: 1,
      darkOpacity: 1
    ),
    Self(
      role: .inverseBackground,
      asset: "dsInverseBackground",
      light: "000000",
      dark: "FFFFFF",
      increasedLight: "000000",
      increasedDark: "FFFFFF",
      opacity: 1,
      darkOpacity: 1
    ),
    Self(
      role: .inverseLabel,
      asset: "dsInverseLabel",
      light: "FFFFFF",
      dark: "000000",
      increasedLight: "FFFFFF",
      increasedDark: "000000",
      opacity: 1,
      darkOpacity: 1
    ),
    Self(
      role: .inverseAccent,
      asset: "dsInverseAccent",
      light: "0091FF",
      dark: "1E6EF4",
      increasedLight: "5CB8FF",
      increasedDark: "1E6EF4",
      opacity: 1,
      darkOpacity: 1
    ),
    Self(
      role: .dimming,
      asset: "dsDimming",
      light: "000000",
      dark: "000000",
      increasedLight: "000000",
      increasedDark: "000000",
      opacity: 0.2,
      darkOpacity: 0.48
    )
  ]

  /// The watch is always dark, so its light value is the dark one.
  var platformLight: String {
    #if os(watchOS)
    dark
    #else
    light
    #endif
  }

  var platformOpacity: Float {
    #if os(watchOS)
    darkOpacity
    #else
    opacity
    #endif
  }

  var platformDark: String {
    #if os(macOS)
    mac?.dark ?? dark
    #else
    dark
    #endif
  }

  var testDescription: String {
    asset
  }
}

struct ChainedCase: CustomTestStringConvertible {
  let role: DSColorRole
  let theme: @Sendable () -> DSColorTheme

  var testDescription: String {
    path(role)
  }
}

struct ColorStaticCase: CustomTestStringConvertible {
  let name: String
  let color: Color
  let role: DSColorRole

  var testDescription: String {
    name
  }

  static let all = [
    Self(name: "dsGroupedBackground", color: .dsGroupedBackground, role: .groupedBackground),
    Self(name: "dsGroupedBackgroundSecondary", color: .dsGroupedBackgroundSecondary, role: .groupedBackgroundSecondary),
    Self(name: "dsSeparatorOpaque", color: .dsSeparatorOpaque, role: .separatorOpaque),
    Self(name: "dsAccent", color: .dsAccent, role: .family(.accent, .base)),
    Self(name: "dsAccentBackground", color: .dsAccentBackground, role: .family(.accent, .background)),
    Self(name: "dsAccentLabel", color: .dsAccentLabel, role: .family(.accent, .label)),
    Self(name: "dsAccentProminentLabel", color: .dsAccentProminentLabel, role: .family(.accent, .prominentLabel)),
    Self(name: "dsSecondaryAccent", color: .dsSecondaryAccent, role: .family(.secondaryAccent, .base)),
    Self(
      name: "dsSecondaryAccentBackground",
      color: .dsSecondaryAccentBackground,
      role: .family(.secondaryAccent, .background)
    ),
    Self(name: "dsSecondaryAccentLabel", color: .dsSecondaryAccentLabel, role: .family(.secondaryAccent, .label)),
    Self(
      name: "dsSecondaryAccentProminentLabel",
      color: .dsSecondaryAccentProminentLabel,
      role: .family(.secondaryAccent, .prominentLabel)
    ),
    Self(name: "dsTertiaryAccent", color: .dsTertiaryAccent, role: .family(.tertiaryAccent, .base)),
    Self(
      name: "dsTertiaryAccentBackground",
      color: .dsTertiaryAccentBackground,
      role: .family(.tertiaryAccent, .background)
    ),
    Self(name: "dsTertiaryAccentLabel", color: .dsTertiaryAccentLabel, role: .family(.tertiaryAccent, .label)),
    Self(
      name: "dsTertiaryAccentProminentLabel",
      color: .dsTertiaryAccentProminentLabel,
      role: .family(.tertiaryAccent, .prominentLabel)
    ),
    Self(name: "dsError", color: .dsError, role: .family(.error, .base)),
    Self(name: "dsErrorBackground", color: .dsErrorBackground, role: .family(.error, .background)),
    Self(name: "dsErrorLabel", color: .dsErrorLabel, role: .family(.error, .label)),
    Self(name: "dsErrorProminentLabel", color: .dsErrorProminentLabel, role: .family(.error, .prominentLabel)),
    Self(name: "dsSuccess", color: .dsSuccess, role: .family(.success, .base)),
    Self(name: "dsSuccessBackground", color: .dsSuccessBackground, role: .family(.success, .background)),
    Self(name: "dsSuccessLabel", color: .dsSuccessLabel, role: .family(.success, .label)),
    Self(name: "dsSuccessProminentLabel", color: .dsSuccessProminentLabel, role: .family(.success, .prominentLabel)),
    Self(name: "dsWarning", color: .dsWarning, role: .family(.warning, .base)),
    Self(name: "dsWarningBackground", color: .dsWarningBackground, role: .family(.warning, .background)),
    Self(name: "dsWarningLabel", color: .dsWarningLabel, role: .family(.warning, .label)),
    Self(name: "dsWarningProminentLabel", color: .dsWarningProminentLabel, role: .family(.warning, .prominentLabel)),
    Self(name: "dsInfo", color: .dsInfo, role: .family(.info, .base)),
    Self(name: "dsInfoBackground", color: .dsInfoBackground, role: .family(.info, .background)),
    Self(name: "dsInfoLabel", color: .dsInfoLabel, role: .family(.info, .label)),
    Self(name: "dsInfoProminentLabel", color: .dsInfoProminentLabel, role: .family(.info, .prominentLabel)),
    Self(name: "dsInverseBackground", color: .dsInverseBackground, role: .inverseBackground),
    Self(name: "dsInverseLabel", color: .dsInverseLabel, role: .inverseLabel),
    Self(name: "dsInverseAccent", color: .dsInverseAccent, role: .inverseAccent),
    Self(name: "dsDimming", color: .dsDimming, role: .dimming),
    Self(name: "dsShadow", color: .dsShadow, role: .shadow)
  ]
}

struct ThemeValueCase: CustomTestStringConvertible {
  let role: DSColorRole
  let value: @Sendable (DSColorTheme) -> Color

  var testDescription: String {
    path(role)
  }

  static let all = [
    Self(role: .groupedBackground) { $0.groupedBackground },
    Self(role: .groupedBackgroundSecondary) { $0.groupedBackgroundSecondary },
    Self(role: .separatorOpaque) { $0.separatorOpaque },
    Self(role: .family(.accent, .base)) { $0.accent },
    Self(role: .family(.accent, .background)) { $0.accentBackground },
    Self(role: .family(.accent, .label)) { $0.accentLabel },
    Self(role: .family(.accent, .prominentLabel)) { $0.accentProminentLabel },
    Self(role: .family(.secondaryAccent, .base)) { $0.secondaryAccent },
    Self(role: .family(.secondaryAccent, .background)) { $0.secondaryAccentBackground },
    Self(role: .family(.secondaryAccent, .label)) { $0.secondaryAccentLabel },
    Self(role: .family(.secondaryAccent, .prominentLabel)) { $0.secondaryAccentProminentLabel },
    Self(role: .family(.tertiaryAccent, .base)) { $0.tertiaryAccent },
    Self(role: .family(.tertiaryAccent, .background)) { $0.tertiaryAccentBackground },
    Self(role: .family(.tertiaryAccent, .label)) { $0.tertiaryAccentLabel },
    Self(role: .family(.tertiaryAccent, .prominentLabel)) { $0.tertiaryAccentProminentLabel },
    Self(role: .family(.error, .base)) { $0.error },
    Self(role: .family(.error, .background)) { $0.errorBackground },
    Self(role: .family(.error, .label)) { $0.errorLabel },
    Self(role: .family(.error, .prominentLabel)) { $0.errorProminentLabel },
    Self(role: .family(.success, .base)) { $0.success },
    Self(role: .family(.success, .background)) { $0.successBackground },
    Self(role: .family(.success, .label)) { $0.successLabel },
    Self(role: .family(.success, .prominentLabel)) { $0.successProminentLabel },
    Self(role: .family(.warning, .base)) { $0.warning },
    Self(role: .family(.warning, .background)) { $0.warningBackground },
    Self(role: .family(.warning, .label)) { $0.warningLabel },
    Self(role: .family(.warning, .prominentLabel)) { $0.warningProminentLabel },
    Self(role: .family(.info, .base)) { $0.info },
    Self(role: .family(.info, .background)) { $0.infoBackground },
    Self(role: .family(.info, .label)) { $0.infoLabel },
    Self(role: .family(.info, .prominentLabel)) { $0.infoProminentLabel },
    Self(role: .inverseBackground) { $0.inverseBackground },
    Self(role: .inverseLabel) { $0.inverseLabel },
    Self(role: .inverseAccent) { $0.inverseAccent },
    Self(role: .dimming) { $0.dimming },
    Self(role: .shadow) { $0.shadow }
  ]
}

let literalColor = Color(red: 0.5, green: 0.25, blue: 1)
let literalRGBA: [Float] = [0.5, 0.25, 1, 1]
