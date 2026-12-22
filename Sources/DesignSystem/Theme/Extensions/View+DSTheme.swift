import SwiftUI

public extension View {
  func dsTheme(_ theme: DSTheme) -> some View {
    modifier(DSThemeModifier(theme: theme))
  }
}

private struct DSThemeModifier: ViewModifier {
  let theme: DSTheme

  func body(content: Content) -> some View {
    let accent = theme.colors.accentColors.customBase

    content
      .environment(\.dsTheme, theme)
      .dsRestoresEnvironment(accent == nil)
      .tint(tint(for: accent))
      .dsSavesEnvironment()
  }

  #if os(macOS)
  /// Some controls turn a `Color` tint into an `NSColor`, which is resolved without `dsTheme`, so an accent that is
  /// another role would lose the theme's color.
  private func tint(for accent: Color?) -> AnyShapeStyle? {
    accent.map { AnyShapeStyle(DSThemedColorStyle(color: $0, theme: theme)) }
  }
  #else
  private func tint(for accent: Color?) -> Color? {
    accent
  }
  #endif
}

#if os(macOS)
/// It carries its theme, because a theme below may be another one.
private struct DSThemedColorStyle: ShapeStyle {
  let color: Color
  let theme: DSTheme

  func resolve(in environment: EnvironmentValues) -> Color.Resolved {
    var environment = environment
    environment.dsTheme = theme
    return color.resolve(in: environment.resolving(.family(.accent, .base)))
  }
}
#endif
