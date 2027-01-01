import SwiftUI

public struct DSThemeColorShapeStyle: ShapeStyle, DSRoleShapeStyle, Hashable {
  let role: DSColorRole

  public func resolve(in environment: EnvironmentValues) -> Color.Resolved {
    environment.dsTheme.colors.resolvedColor(for: role, in: environment)
  }
}

public extension ShapeStyle where Self == DSThemeColorShapeStyle {
  static var dsDimming: Self {
    Self(role: .dimming)
  }

  static var dsShadow: Self {
    Self(role: .shadow)
  }
}
