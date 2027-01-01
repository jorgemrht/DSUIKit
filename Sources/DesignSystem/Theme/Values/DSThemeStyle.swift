import SwiftUI

enum DSThemeStyle {
  case system(DSSystemStyle)
  case color(Color)
  case role(DSColorRole)
  case custom(AnyShapeStyle)

  init(_ style: some ShapeStyle) {
    if let color = style as? Color {
      self = .color(color)
    } else if let role = (style as? any DSRoleShapeStyle)?.role {
      self = .role(role)
    } else {
      self = .custom(AnyShapeStyle(style))
    }
  }

  init(_ color: Color?, default system: DSSystemStyle) {
    self = color.map(Self.color) ?? .system(system)
  }

  var shapeStyle: AnyShapeStyle {
    switch self {
    case let .system(system): system.shapeStyle
    case let .color(color): AnyShapeStyle(color)
    case let .role(role): AnyShapeStyle(DSThemeShapeStyle(role: role))
    case let .custom(style): style
    }
  }
}
