import SwiftUI

#if !os(watchOS)
public extension View {
  func dsMenu(_ hierarchy: DSButtonHierarchy, tint: some ShapeStyle = DSAutomaticShapeStyle()) -> some View {
    modifier(DSMenuModifier(kind: hierarchy.kind, tint: DSTint(tint)))
  }
}

private struct DSMenuModifier: ViewModifier {
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle
  @Environment(\.dsTheme) private var theme

  let kind: DSButtonKind
  let tint: DSTint?

  func body(content: Content) -> some View {
    let resolvedTint = DSTint.resolved(tint, role: nil, kind: kind)

    kind.styled(content.menuStyle(.button))
      .tint(resolvedTint?.style)
      .buttonBorderShape(inheritedCornerStyle?.buttonBorderShape ?? .automatic)
      .modifier(DSEnabledForeground(color: resolvedTint?.label(role: nil, kind: kind, in: theme.colors)))
  }
}

#if DEBUG
#Preview("Menus") {
  DSThemePreview {
    VStack(spacing: .spacingS) {
      ForEach(DSButtonHierarchy.allCases, id: \.self) { hierarchy in
        Menu {
          Button {} label: { Text(verbatim: "Action") }
        } label: {
          Text(verbatim: "Menu")
        }
        .dsMenu(hierarchy)
      }
    }
  }
}
#endif
#endif
