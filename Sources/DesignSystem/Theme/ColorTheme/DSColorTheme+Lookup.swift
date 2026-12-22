import SwiftUI

extension DSColorTheme {
  func value(for role: DSColorRole) -> DSRoleValue {
    switch role {
    case .label: .style(labelStyle)
    case .labelSecondary: .style(labelSecondaryStyle)
    case .labelTertiary: .style(labelTertiaryStyle)
    case .labelQuaternary: .style(labelQuaternaryStyle)
    case .placeholder: .style(placeholderStyle)
    case .link: .style(linkStyle)
    case .background: .style(backgroundStyle)
    case .backgroundSecondary: .style(backgroundSecondaryStyle)
    case .backgroundTertiary: .style(backgroundTertiaryStyle)
    case .fill: .style(fillStyle)
    case .fillSecondary: .style(fillSecondaryStyle)
    case .fillTertiary: .style(fillTertiaryStyle)
    case .fillQuaternary: .style(fillQuaternaryStyle)
    case .fillQuinary: .style(fillQuinaryStyle)
    case .separator: .style(separatorStyle)
    case .groupedBackground: .color(groupedBackground)
    case .groupedBackgroundSecondary: .color(groupedBackgroundSecondary)
    case .separatorOpaque: .color(separatorOpaque)
    case let .family(family, member): .color(colors(of: family).color(for: member))
    case .inverseBackground: .color(inverseBackground)
    case .inverseLabel: .color(inverseLabel)
    case .inverseAccent: .color(inverseAccent)
    case .dimming: .color(dimming)
    case .shadow: .color(shadow)
    }
  }

  func style(for role: DSColorRole) -> AnyShapeStyle {
    switch value(for: role) {
    case let .style(style): style.shapeStyle
    case let .color(color): AnyShapeStyle(color)
    }
  }

  func style(for role: DSColorRole, in environment: EnvironmentValues) -> AnyShapeStyle {
    if role.yieldsToSelection(in: environment.backgroundProminence) {
      return Self.default.style(for: role)
    }
    guard !environment.dsResolvingRoles.contains(role) else {
      return Self.default.style(for: role, in: environment.withoutResolvingRoles)
    }
    return switch value(for: role) {
    case let .style(.system(system)): system.shapeStyle
    case let .style(.color(color)), let .color(color):
      AnyShapeStyle(color.resolve(in: environment.resolving(role)))
    case let .style(.role(other)): style(for: other, in: environment.resolving(role))
    case let .style(.custom(style)): style
    }
  }

  func resolvedColor(for role: DSColorRole, in environment: EnvironmentValues) -> Color.Resolved {
    guard !environment.dsResolvingRoles.contains(role) else {
      return Self.default.resolvedColor(for: role, in: environment.withoutResolvingRoles)
    }
    return (color(for: role) ?? .clear).resolve(in: environment.resolving(role))
  }

  func themeStyle(for role: DSColorRole) -> DSThemeStyle? {
    guard case let .style(style) = value(for: role) else { return nil }
    return style
  }

  func color(for role: DSColorRole) -> Color? {
    guard case let .color(color) = value(for: role) else { return nil }
    return color
  }

  func colors(of family: DSColorFamily) -> DSColorFamilyColors {
    switch family {
    case .accent: accentColors
    case .secondaryAccent: secondaryAccentColors
    case .tertiaryAccent: tertiaryAccentColors
    case .error: errorColors
    case .success: successColors
    case .warning: warningColors
    case .info: infoColors
    }
  }
}

extension DSColorRole {
  func yieldsToSelection(in prominence: BackgroundProminence) -> Bool {
    guard prominence == .increased else { return false }
    return switch self {
    case .label, .labelSecondary, .labelTertiary, .labelQuaternary: true
    default: false
    }
  }
}
