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
  /// Without these overloads `.tint(.dsAccent)` takes `Color.dsAccent`. On macOS some controls, such as the switch, turn
  /// that color into an `NSColor`, which is resolved without `dsTheme`. The role as a shape style keeps the theme.
  func tint<Role: ShapeStyle & Hashable>(role: Role) -> some View where Role.Resolved == Color.Resolved {
    #if os(macOS)
    tint(AnyShapeStyle(role))
    #else
    tint(Color(role))
    #endif
  }
}
