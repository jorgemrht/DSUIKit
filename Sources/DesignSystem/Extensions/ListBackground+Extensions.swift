import SwiftUI

public extension View {
  func dsListBackgroundColor(_ color: some ShapeStyle) -> some View {
    modifier(DSListBackground(color: DSAppearanceColor(color)))
  }
}

private struct DSListBackground: ViewModifier {
  @Environment(\.dsTheme) private var theme

  let color: DSAppearanceColor

  func body(content: Content) -> some View {
    #if os(tvOS)
    content
      .background(color)
    #else
    content
      .scrollContentBackground(.hidden)
      .background(color.overWindow(in: theme.colors))
    #endif
  }
}

#if DEBUG
#Preview {
  DSThemePreview {
    Form {
      Section {
        Text(verbatim: "Primary surface")
          .foregroundStyle(.dsLabel)

        Text(verbatim: "Secondary surface")
          .foregroundStyle(.dsLabel.secondary)
      }
    }
    .dsListBackgroundColor(.dsGroupedBackground)
  }
}
#endif
