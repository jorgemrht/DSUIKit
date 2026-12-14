#if DEBUG || SHOWCASE
#if SHOWCASE
import dsUIkit
#endif
import SwiftUI

extension DSTheme {
  static let custom = DSTheme(colors: .custom)
}

extension DSColorTheme {
  static let customPalette: [String: Color] = [
    "dsLabel": .custom(0x051416, 0xFFFFFF),
    "dsLabel.secondary": .custom(0x575757, 0xC4C4C4, increasedLight: 0x4D4D4D, increasedDark: 0xE0E0E0),
    "dsLabel.tertiary": .custom(0x8D8D8D, 0x727272, increasedLight: 0x767676, increasedDark: 0x757575),
    "dsLabel.quaternary": .custom(0xE4E4E4, 0x384461),
    "dsPlaceholder": .custom(0x8D8D8D, 0x727272, increasedLight: 0x767676, increasedDark: 0x757575),
    "dsLink": .custom(0x384FEA, 0x1EC1FD, increasedLight: 0x263FE8, increasedDark: 0x1EC1FD),
    "dsBackground": .custom(0xFFFFFF, 0x000000),
    "dsBackground.secondary": .custom(0xECECEC, 0x384461),
    "dsBackground.tertiary": .custom(0xFFFFFF, 0x505F83),
    "dsGroupedBackground": .custom(0xF2F2F2, 0x051423),
    "dsGroupedBackground.secondary": .custom(0xFFFFFF, 0x23344A),
    "dsFill": .custom(0xE2E2E2, 0x172538),
    "dsFill.secondary": .custom(0xE8E8E8, 0x384461),
    "dsFill.tertiary": .custom(0xF2F2F2, 0x111727),
    "dsFill.quaternary": .custom(0x000000, 0x19344A, lightOpacity: 0.05, darkOpacity: 0.5),
    "dsSeparator": .custom(0xE2E2E2, 0x384461, increasedLight: 0x949494, increasedDark: 0x4A5A80),
    "dsSeparator.opaque": .custom(0x979797, 0x979797, increasedLight: 0x767676, increasedDark: 0x979797),
    "dsAccent": .custom(0xF05238, 0xDD5D43, increasedLight: 0xE12E11, increasedDark: 0xE8755E),
    "dsAccent.background": .custom(0xFFB164, 0x23344A, lightOpacity: 0.9),
    "dsAccent.label": .custom(0x801A1A, 0xFFFFFF, increasedLight: 0x6D1616, increasedDark: 0xFFFFFF),
    "dsSecondaryAccent": .custom(0xA268C1, 0xA268C1, increasedLight: 0x9A5BBC, increasedDark: 0x9A5BBC),
    "dsTertiaryAccent": .custom(0x384FEA, 0x1EC1FD, increasedLight: 0x263FE8, increasedDark: 0x1EC1FD),
    "dsTertiaryAccent.prominentLabel": .custom(0xFFFFFF, 0x051416),
    "dsError": .custom(0xC8102E, 0xF8778D, increasedLight: 0xB0102A, increasedDark: 0xF98B9D),
    "dsError.prominentLabel": .custom(0xFFFFFF, 0x051416),
    "dsSuccess": .custom(0x0C9C0C, 0x0BF20B, increasedLight: 0x086808, increasedDark: 0x0BF20B),
    "dsSuccess.prominentLabel": .custom(0xFFFFFF, 0x051416),
    "dsWarning": .custom(0x78492A, 0xFFA14F),
    "dsWarning.prominentLabel": .custom(0xFFFFFF, 0x051416),
    "dsInfo": .custom(0x047CB0, 0x4EB0CC, increasedLight: 0x035E86, increasedDark: 0x4EB0CC),
    "dsInfo.prominentLabel": .custom(0xFFFFFF, 0x051416),
    "dsInverseBackground": .custom(0x051416, 0xFFFFFF),
    "dsInverseLabel": .custom(0xFFFFFF, 0x051416),
    "dsInverseAccent": .custom(0x1EC1FD, 0x384FEA)
  ]

  static let custom = DSColorTheme(
    label: customPalette["dsLabel"],
    labelSecondary: customPalette["dsLabel.secondary"],
    labelTertiary: customPalette["dsLabel.tertiary"],
    labelQuaternary: customPalette["dsLabel.quaternary"],
    placeholder: customPalette["dsPlaceholder"],
    link: customPalette["dsLink"],
    background: customPalette["dsBackground"],
    backgroundSecondary: customPalette["dsBackground.secondary"],
    backgroundTertiary: customPalette["dsBackground.tertiary"],
    groupedBackground: customPalette["dsGroupedBackground"],
    groupedBackgroundSecondary: customPalette["dsGroupedBackground.secondary"],
    fill: customPalette["dsFill"],
    fillSecondary: customPalette["dsFill.secondary"],
    fillTertiary: customPalette["dsFill.tertiary"],
    fillQuaternary: customPalette["dsFill.quaternary"],
    separator: customPalette["dsSeparator"],
    separatorOpaque: customPalette["dsSeparator.opaque"],
    accent: customPalette["dsAccent"],
    accentBackground: customPalette["dsAccent.background"],
    accentLabel: customPalette["dsAccent.label"],
    secondaryAccent: customPalette["dsSecondaryAccent"],
    tertiaryAccent: customPalette["dsTertiaryAccent"],
    tertiaryAccentProminentLabel: customPalette["dsTertiaryAccent.prominentLabel"],
    error: customPalette["dsError"],
    errorProminentLabel: customPalette["dsError.prominentLabel"],
    success: customPalette["dsSuccess"],
    successProminentLabel: customPalette["dsSuccess.prominentLabel"],
    warning: customPalette["dsWarning"],
    warningProminentLabel: customPalette["dsWarning.prominentLabel"],
    info: customPalette["dsInfo"],
    infoProminentLabel: customPalette["dsInfo.prominentLabel"],
    inverseBackground: customPalette["dsInverseBackground"],
    inverseLabel: customPalette["dsInverseLabel"],
    inverseAccent: customPalette["dsInverseAccent"]
  )
}
#endif
