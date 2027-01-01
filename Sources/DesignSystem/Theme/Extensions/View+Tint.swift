import SwiftUI

public extension View {
  func tint(_ role: DSColorFamilyShapeStyle) -> some View {
    tint(role: role)
  }

  func tint(_ role: DSGroupedBackgroundShapeStyle) -> some View {
    tint(role: role)
  }

  func tint(_ role: DSThemeColorShapeStyle) -> some View {
    tint(role: role)
  }
}

private extension View {
  func tint<Role: ShapeStyle & Hashable>(role: Role) -> some View where Role.Resolved == Color.Resolved {
    #if os(macOS)
    tint(AnyShapeStyle(role))
    #else
    tint(Color(role))
    #endif
  }
}
