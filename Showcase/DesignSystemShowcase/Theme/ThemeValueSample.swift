import DSUIKit
import SwiftUI

enum ThemeValueSample: CaseIterable, Identifiable {
  case label
  case labelSecondary
  case backgroundSecondary
  case fill
  case separator
  case groupedBackground
  case separatorOpaque
  case accent
  case accentBackground
  case secondaryAccent
  case success
  case successProminentLabel
  case error
  case errorProminentLabel
  case inverseBackground
  case dimming
  case shadow

  var id: Self {
    self
  }

  var code: String {
    "theme.colors.\(self)"
  }

  func style(in colors: DSColorTheme) -> AnyShapeStyle {
    switch self {
    case .label: colors.label
    case .labelSecondary: colors.labelSecondary
    case .backgroundSecondary: colors.backgroundSecondary
    case .fill: colors.fill
    case .separator: colors.separator
    case .groupedBackground: AnyShapeStyle(colors.groupedBackground)
    case .separatorOpaque: AnyShapeStyle(colors.separatorOpaque)
    case .accent: AnyShapeStyle(colors.accent)
    case .accentBackground: AnyShapeStyle(colors.accentBackground)
    case .secondaryAccent: AnyShapeStyle(colors.secondaryAccent)
    case .success: AnyShapeStyle(colors.success)
    case .successProminentLabel: AnyShapeStyle(colors.successProminentLabel)
    case .error: AnyShapeStyle(colors.error)
    case .errorProminentLabel: AnyShapeStyle(colors.errorProminentLabel)
    case .inverseBackground: AnyShapeStyle(colors.inverseBackground)
    case .dimming: AnyShapeStyle(colors.dimming)
    case .shadow: AnyShapeStyle(colors.shadow)
    }
  }
}
