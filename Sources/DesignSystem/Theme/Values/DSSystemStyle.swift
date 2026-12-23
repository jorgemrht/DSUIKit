import SwiftUI

enum DSSystemStyle: Hashable {
  case primary
  case secondary
  case tertiary
  case quaternary
  case quinary
  case placeholder
  case link
  case background
  case backgroundSecondary
  case backgroundTertiary
  case fill
  case fillSecondary
  case fillTertiary
  case fillQuaternary
  case fillQuinary
  case separator

  var shapeStyle: AnyShapeStyle {
    switch self {
    case .primary: Self.primaryStyle
    case .secondary: Self.secondaryStyle
    case .tertiary: Self.tertiaryStyle
    case .quaternary: Self.quaternaryStyle
    case .quinary: Self.quinaryStyle
    case .placeholder: Self.placeholderStyle
    case .link: Self.linkStyle
    case .background: Self.backgroundStyle
    case .backgroundSecondary: Self.backgroundSecondaryStyle
    case .backgroundTertiary: Self.backgroundTertiaryStyle
    case .fill: Self.fillStyle
    case .fillSecondary: Self.fillSecondaryStyle
    case .fillTertiary: Self.fillTertiaryStyle
    case .fillQuaternary: Self.fillQuaternaryStyle
    case .fillQuinary: Self.fillQuinaryStyle
    case .separator: Self.separatorStyle
    }
  }

  private static let primaryStyle = AnyShapeStyle(.primary)
  private static let secondaryStyle = AnyShapeStyle(.secondary)
  private static let tertiaryStyle = AnyShapeStyle(.tertiary)
  private static let quaternaryStyle = AnyShapeStyle(.quaternary)
  private static let quinaryStyle = AnyShapeStyle(.quinary)
  private static let placeholderStyle = AnyShapeStyle(.placeholder)
  private static let linkStyle = AnyShapeStyle(.link)
  private static let backgroundStyle = AnyShapeStyle(.background)
  private static let backgroundSecondaryStyle = AnyShapeStyle(.background.secondary)
  private static let backgroundTertiaryStyle = AnyShapeStyle(.background.tertiary)
  #if os(visionOS)
  private static let fillStyle = AnyShapeStyle(.fill.tertiary)
  private static let fillSecondaryStyle = AnyShapeStyle(.fill.tertiary)
  #else
  private static let fillStyle = AnyShapeStyle(.fill)
  private static let fillSecondaryStyle = AnyShapeStyle(.fill.secondary)
  #endif
  private static let fillTertiaryStyle = AnyShapeStyle(.fill.tertiary)
  private static let fillQuaternaryStyle = AnyShapeStyle(.fill.quaternary)
  private static let fillQuinaryStyle = AnyShapeStyle(.fill.quinary)
  private static let separatorStyle = AnyShapeStyle(.separator)
}
