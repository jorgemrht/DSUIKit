import SwiftUI

public struct DSLabelShapeStyle: ShapeStyle, DSRoleShapeStyle, Hashable {
  let role: DSColorRole

  public func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
    environment.dsTheme.colors.style(for: role, in: environment)
  }

  public var secondary: Self {
    Self(role: .labelSecondary)
  }

  public var tertiary: Self {
    Self(role: .labelTertiary)
  }

  public var quaternary: Self {
    Self(role: .labelQuaternary)
  }

  public var quinary: Self {
    Self(role: .labelQuinary)
  }
}

public extension ShapeStyle where Self == DSLabelShapeStyle {
  static var dsLabel: Self {
    Self(role: .label)
  }
}
