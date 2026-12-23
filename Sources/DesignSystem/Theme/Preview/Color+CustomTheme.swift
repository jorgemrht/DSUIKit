#if DEBUG || SHOWCASE
#if SHOWCASE
import DSUIKit
#endif
import SwiftUI

extension Color {
  static func custom(
    _ light: UInt32,
    _ dark: UInt32,
    increasedLight: UInt32? = nil,
    increasedDark: UInt32? = nil,
    lightOpacity: Float = 1,
    darkOpacity: Float = 1
  ) -> Color {
    Color(
      CustomThemeColor(
        light: .hex(light, opacity: lightOpacity),
        dark: .hex(dark, opacity: darkOpacity),
        increasedLight: .hex(increasedLight ?? light, opacity: lightOpacity),
        increasedDark: .hex(increasedDark ?? dark, opacity: darkOpacity)
      )
    )
  }
}

extension Color.Resolved {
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
