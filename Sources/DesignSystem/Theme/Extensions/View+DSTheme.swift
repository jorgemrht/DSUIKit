import SwiftUI

public extension View {
  func dsTheme(_ theme: DSTheme) -> some View {
    modifier(DSThemeModifier(theme: theme))
  }
}

private struct DSThemeModifier: ViewModifier {
  let theme: DSTheme

  func body(content: Content) -> some View {
    if let accent = theme.colors.accentColors.customBase {
      content
        .tint(accent)
        .environment(\.dsTheme, theme)
    } else {
      content
        .environment(\.dsTheme, theme)
    }
  }
}
