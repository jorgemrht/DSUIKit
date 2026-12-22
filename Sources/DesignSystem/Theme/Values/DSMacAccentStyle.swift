#if os(macOS)
import AppKit
import SwiftUI

/// Apple's accent color without the tint.
///
/// On macOS, `Color.accentColor` takes the tint of the view being drawn. As part of that tint it asks for itself until
/// the stack overflows, and the environment cannot stop it: SwiftUI starts a new one on every turn.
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
