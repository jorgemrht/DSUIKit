import SwiftUI

#if !os(watchOS)
public struct DSMenuStyle: MenuStyle {
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle
  @Environment(\.dsTheme) private var theme
  @Environment(\.prominentLabelNeedsContrast) private var needsContrast
  #if os(tvOS)
  @FocusState private var isFocused: Bool
  #endif

  let kind: DSButtonKind
  let tint: DSTint?

  public func makeBody(configuration: Configuration) -> some View {
    let resolvedTint = DSTint.resolved(tint, role: nil, kind: kind, in: theme.colors)
    let foreground = DSTint.label(
      of: resolvedTint,
      role: nil,
      kind: kind,
      in: theme.colors,
      needsContrast: needsContrast
    )

    kind.styled(Menu(configuration).menuStyle(.button))
      .tint(resolvedTint?.style)
      .buttonBorderShape(inheritedCornerStyle?.buttonBorderShape ?? .automatic)
      #if os(tvOS)
      .focused($isFocused)
      .modifier(DSEnabledForeground(color: isFocused ? nil : foreground, kind: kind))
      #else
      .modifier(DSEnabledForeground(color: foreground, kind: kind))
      #endif
  }
}

public extension MenuStyle where Self == DSMenuStyle {
  static func ds(_ hierarchy: DSButtonHierarchy, tint: some ShapeStyle = DSAutomaticShapeStyle()) -> Self {
    .init(kind: hierarchy.kind, tint: DSTint(tint))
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
        .menuStyle(.ds(hierarchy))
      }
    }
  }
}
#endif
#endif
