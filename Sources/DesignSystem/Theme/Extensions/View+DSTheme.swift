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
      .tint(accent)
      .dsSavesEnvironment()
  }
}
