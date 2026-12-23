import SwiftUI

public struct DSFillShapeStyle: ShapeStyle, DSRoleShapeStyle, Hashable {
  let role: DSColorRole

  public func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
    environment.dsTheme.colors.style(for: role, in: environment)
  }

  public var secondary: Self {
    Self(role: .fillSecondary)
  }

  public var tertiary: Self {
    Self(role: .fillTertiary)
  }

  public var quaternary: Self {
    Self(role: .fillQuaternary)
  }

  public var quinary: Self {
    Self(role: .fillQuinary)
  }
}

public extension ShapeStyle where Self == DSFillShapeStyle {
  static var dsFill: Self {
    Self(role: .fill)
  }
}
