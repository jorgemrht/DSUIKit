import SwiftUI

public struct DSThemeShapeStyle: ShapeStyle, DSRoleShapeStyle, Hashable {
  let role: DSColorRole

  public func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
    environment.dsTheme.colors.style(for: role, in: environment)
  }
}

public extension ShapeStyle where Self == DSThemeShapeStyle {
  static var dsPlaceholder: Self {
    Self(role: .placeholder)
  }

  static var dsLink: Self {
    Self(role: .link)
  }
}
