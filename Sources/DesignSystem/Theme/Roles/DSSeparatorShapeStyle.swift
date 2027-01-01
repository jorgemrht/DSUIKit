import SwiftUI

public struct DSSeparatorShapeStyle: ShapeStyle, DSRoleShapeStyle, Hashable {
  let role: DSColorRole

  public func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
    environment.dsTheme.colors.style(for: role, in: environment)
  }

  public var opaque: DSThemeColorShapeStyle {
    DSThemeColorShapeStyle(role: .separatorOpaque)
  }
}

public extension ShapeStyle where Self == DSSeparatorShapeStyle {
  static var dsSeparator: Self {
    Self(role: .separator)
  }
}
