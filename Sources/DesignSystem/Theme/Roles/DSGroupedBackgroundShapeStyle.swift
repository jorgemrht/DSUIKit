import SwiftUI

public struct DSGroupedBackgroundShapeStyle: ShapeStyle, DSRoleShapeStyle, Hashable {
  let role: DSColorRole

  public func resolve(in environment: EnvironmentValues) -> Color.Resolved {
    DSThemeColorShapeStyle(role: role).resolve(in: environment)
  }

  public var secondary: Self {
    Self(role: .groupedBackgroundSecondary)
  }

  public var tertiary: Self {
    Self(role: .groupedBackgroundTertiary)
  }
}

public extension ShapeStyle where Self == DSGroupedBackgroundShapeStyle {
  static var dsGroupedBackground: Self {
    Self(role: .groupedBackground)
  }
}
