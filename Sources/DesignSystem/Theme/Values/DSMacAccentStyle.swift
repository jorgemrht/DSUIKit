#if os(macOS)
import AppKit
import SwiftUI

struct DSMacAccentStyle: ShapeStyle, Hashable {
  func resolve(in environment: EnvironmentValues) -> Color.Resolved {
    var accent = CGColor(gray: 0, alpha: 0)
    NSAppearance(named: Self.appearanceName(in: environment))?.performAsCurrentDrawingAppearance {
      accent = NSColor.controlAccentColor.cgColor
    }
    return Color(cgColor: accent).resolve(in: environment)
  }

  private static func appearanceName(in environment: EnvironmentValues) -> NSAppearance.Name {
    switch (environment.colorScheme, environment.colorSchemeContrast) {
    case (.dark, .increased): .accessibilityHighContrastDarkAqua
    case (.dark, _): .darkAqua
    case (_, .increased): .accessibilityHighContrastAqua
    default: .aqua
    }
  }
}
#endif
