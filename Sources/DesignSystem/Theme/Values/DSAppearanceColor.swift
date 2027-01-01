import SwiftUI

public struct DSAppearanceColor: ShapeStyle {
  enum Value {
    case role(DSColorRole)
    case style(DSThemeStyle)
  }

  let value: Value
  let opacity: Double

  init(_ style: some ShapeStyle, opacity: Double = 1) {
    if let appearanceColor = style as? Self {
      self.init(value: appearanceColor.value, opacity: appearanceColor.opacity * opacity)
    } else if let role = (style as? any DSRoleShapeStyle)?.role {
      self.init(value: .role(role), opacity: opacity)
    } else {
      self.init(value: .style(DSThemeStyle(style)), opacity: opacity)
    }
  }

  private init(value: Value, opacity: Double) {
    self.value = value
    self.opacity = opacity
  }

  public func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
    let style = switch value {
    case let .role(role): environment.dsTheme.colors.style(for: role, in: environment)
    case let .style(style): style.shapeStyle
    }
    return opacity == 1 ? style : AnyShapeStyle(style.opacity(opacity))
  }

  public var color: Color? {
    let color: Color? = switch value {
    case let .role(role): role.storesColor ? Color(DSThemeColorShapeStyle(role: role)) : nil
    case let .style(.color(color)): color
    case .style: nil
    }
    return color.map { opacity == 1 ? $0 : $0.opacity(opacity) }
  }

  static let clear = Self(Color.clear)
}
