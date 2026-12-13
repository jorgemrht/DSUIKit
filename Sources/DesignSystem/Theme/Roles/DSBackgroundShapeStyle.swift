import SwiftUI

public struct DSBackgroundShapeStyle: ShapeStyle, DSRoleShapeStyle, Hashable {
  let role: DSColorRole

  public func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
    environment.dsTheme.colors.style(for: role, in: environment)
  }

  public var secondary: Self {
    Self(role: .backgroundSecondary)
  }

  public var tertiary: Self {
    Self(role: .backgroundTertiary)
  }
}

public extension ShapeStyle where Self == DSBackgroundShapeStyle {
  static var dsBackground: Self {
    Self(role: .background)
  }
}
