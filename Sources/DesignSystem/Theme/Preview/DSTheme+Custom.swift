#if DEBUG || SHOWCASE
#if SHOWCASE
import dsUIkit
#endif
import SwiftUI

extension DSTheme {
  static let custom = DSTheme(colors: .custom)
}

extension DSColorTheme {
  static let custom = DSColorTheme(
    label: .custom(0x051416, 0xFFFFFF),
    labelSecondary: .custom(0x575757, 0xC4C4C4, increasedLight: 0x4D4D4D, increasedDark: 0xE0E0E0),
    link: .custom(0x384FEA, 0x1EC1FD, increasedLight: 0x263FE8, increasedDark: 0x1EC1FD),
    background: .custom(0xFFFFFF, 0x000000),
    backgroundSecondary: .custom(0xECECEC, 0x384461),
    groupedBackground: .custom(0xF2F2F2, 0x051423),
    groupedBackgroundSecondary: .custom(0xFFFFFF, 0x23344A),
    fillTertiary: .custom(0xF2F2F2, 0x111727),
    separator: .custom(0xE2E2E2, 0x384461, increasedLight: 0x949494, increasedDark: 0x4A5A80),
    separatorOpaque: .custom(0x979797, 0x979797, increasedLight: 0x767676, increasedDark: 0x979797),
    accent: .custom(0xF05238, 0xDD5D43, increasedLight: 0xE12E11, increasedDark: 0xE8755E),
    accentBackground: .custom(0xFFB164, 0x23344A, lightOpacity: 0.9),
    accentLabel: .custom(0x801A1A, 0xFFFFFF, increasedLight: 0x6D1616, increasedDark: 0xFFFFFF),
    secondaryAccent: .custom(0xA268C1, 0xA268C1, increasedLight: 0x9A5BBC, increasedDark: 0x9A5BBC),
    tertiaryAccent: .custom(0x384FEA, 0x1EC1FD, increasedLight: 0x263FE8, increasedDark: 0x1EC1FD),
    tertiaryAccentProminentLabel: .custom(0xFFFFFF, 0x051416),
    error: .custom(0xC8102E, 0xF8778D, increasedLight: 0xB0102A, increasedDark: 0xF98B9D),
    errorProminentLabel: .custom(0xFFFFFF, 0x051416)
  )
}

private extension Color {
  static func custom(
    _ light: UInt32,
    _ dark: UInt32,
    increasedLight: UInt32? = nil,
    increasedDark: UInt32? = nil,
    lightOpacity: Float = 1
  ) -> Color {
    Color(
      CustomThemeColor(
        light: .hex(light, opacity: lightOpacity),
        dark: .hex(dark),
        increasedLight: .hex(increasedLight ?? light, opacity: lightOpacity),
        increasedDark: .hex(increasedDark ?? dark)
      )
    )
  }
}

private struct CustomThemeColor: ShapeStyle, Hashable {
  let light: Color.Resolved
  let dark: Color.Resolved
  let increasedLight: Color.Resolved
  let increasedDark: Color.Resolved

  func resolve(in environment: EnvironmentValues) -> Color.Resolved {
    switch (environment.colorScheme, environment.colorSchemeContrast) {
    case (.dark, .increased): increasedDark
    case (.dark, _): dark
    case (_, .increased): increasedLight
    default: light
    }
  }
}

private extension Color.Resolved {
  static func hex(_ value: UInt32, opacity: Float = 1) -> Self {
    Self(
      red: Float((value >> 16) & 0xFF) / 255,
      green: Float((value >> 8) & 0xFF) / 255,
      blue: Float(value & 0xFF) / 255,
      opacity: opacity
    )
  }
}
#endif
