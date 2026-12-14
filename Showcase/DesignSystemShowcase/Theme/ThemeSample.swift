import dsUIkit
import SwiftUI

enum ThemeSample: CaseIterable, Identifiable {
  case lagoon
  case dusk

  var id: Self {
    self
  }

  var title: LocalizedStringResource {
    switch self {
    case .lagoon: .themeSampleLagoon
    case .dusk: .themeSampleDusk
    }
  }

  var theme: DSTheme {
    switch self {
    case .lagoon: Self.lagoonTheme
    case .dusk: Self.duskTheme
    }
  }

  private static let lagoonTheme = DSTheme(
    colors: DSColorTheme(
      fillQuinary: .mint.opacity(0.08),
      accent: .teal,
      accentBackground: .mint.opacity(0.25),
      accentLabel: .indigo,
      accentProminentLabel: .white,
      secondaryAccent: .indigo,
      error: .pink,
      errorProminentLabel: .white,
      success: .mint,
      successBackground: .mint.opacity(0.2),
      successProminentLabel: .black,
      inverseBackground: .indigo,
      inverseLabel: .white,
      dimming: .teal.opacity(0.3),
      shadow: .teal.opacity(0.4)
    )
    .label(.indigo)
    .backgroundSecondary(
      LinearGradient(
        colors: [.mint.opacity(0.3), .teal.opacity(0.3)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
      )
    )
    .fill(.teal.opacity(0.3))
    .fillTertiary(.mint.opacity(0.25))
    .separator(.teal.opacity(0.6))
    .placeholder(.teal.opacity(0.7))
    .link(.indigo)
  )

  private static let duskTheme = DSTheme(
    colors: DSColorTheme(
      accent: .orange,
      accentProminentLabel: .black,
      secondaryAccent: .purple,
      secondaryAccentBackground: .purple.opacity(0.15),
      secondaryAccentLabel: .purple,
      secondaryAccentProminentLabel: .white,
      tertiaryAccent: .pink,
      tertiaryAccentBackground: .pink.opacity(0.15),
      tertiaryAccentLabel: .brown,
      tertiaryAccentProminentLabel: .white,
      error: .red,
      errorBackground: .red.opacity(0.12),
      errorLabel: .brown,
      success: .green,
      successBackground: .yellow.opacity(0.25),
      successLabel: .brown,
      warning: .yellow,
      warningBackground: .yellow.opacity(0.2),
      warningLabel: .brown,
      warningProminentLabel: .black,
      info: .cyan,
      infoBackground: .cyan.opacity(0.15),
      infoLabel: .brown,
      infoProminentLabel: .black,
      inverseBackground: .brown,
      inverseLabel: .white,
      inverseAccent: .orange,
      dimming: .purple.opacity(0.3),
      shadow: .purple.opacity(0.4)
    )
    .label(.brown)
    .labelSecondary(.orange)
    .labelTertiary(.orange.opacity(0.6))
    .labelQuaternary(.orange.opacity(0.3))
    .background(
      LinearGradient(
        colors: [.orange.opacity(0.15), .purple.opacity(0.15)],
        startPoint: .top,
        endPoint: .bottom
      )
    )
    .backgroundTertiary(.purple.opacity(0.1))
    .fillSecondary(.orange.opacity(0.2))
    .fillQuaternary(.orange.opacity(0.12))
    .fillQuinary(.orange.opacity(0.06))
  )
}
