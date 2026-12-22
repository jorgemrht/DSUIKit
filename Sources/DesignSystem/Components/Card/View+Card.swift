import SwiftUI

public extension EnvironmentValues {
  @Entry var dsCardVariant: DSCardVariant = .filled
  @Entry var dsCardAppearance: DSCardAppearance?
}

public extension View {
  func dsCardVariant(_ variant: DSCardVariant) -> some View {
    environment(\.dsCardVariant, variant)
  }

  func dsCardAppearance(_ appearance: DSCardAppearance?) -> some View {
    environment(\.dsCardAppearance, appearance)
  }

  func dsCard(
    _ variant: DSCardVariant? = nil,
    cornerStyle: DSCornerStyle? = nil,
    padding: CGFloat = .spacingM,
    appearance: DSCardAppearance? = nil,
    showsBorder: Bool = false
  ) -> some View {
    DSCard(
      content: self,
      variant: variant,
      cornerStyle: cornerStyle,
      padding: padding,
      appearance: appearance,
      showsBorder: showsBorder
    )
  }
}

private struct DSCard<Content: View>: View {
  @Environment(\.dsCardVariant) private var inheritedVariant
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle
  @Environment(\.dsCardAppearance) private var inheritedAppearance

  let content: Content
  let variant: DSCardVariant?
  let cornerStyle: DSCornerStyle?
  let padding: CGFloat
  let appearance: DSCardAppearance?
  let showsBorder: Bool

  var body: some View {
    let variant = variant ?? inheritedVariant
    let appearance = appearance ?? inheritedAppearance ?? .default
    let cornerStyle = DSCornerStyle.resolved(
      cornerStyle,
      inherited: inheritedCornerStyle,
      default: .card
    )

    content
      .padding(padding)
      .modifier(DSCornerClip(cornerStyle: cornerStyle))
      .background {
        DSCornerSurface(
          cornerStyle: cornerStyle,
          fill: appearance.containerColor(for: variant),
          outline: appearance.borderColor(for: variant, showsBorder: showsBorder),
          shadow: appearance.shadow(for: variant)
        )
      }
  }
}

#if DEBUG
#Preview("Cards") {
  DSThemePreview {
    VStack(spacing: .spacingM) {
      ForEach(DSCardVariant.allCases, id: \.self) { variant in
        Text(verbatim: "Card")
          .frame(maxWidth: .infinity, alignment: .leading)
          .dsCard(variant)
      }
    }
  }
}

#Preview("Inherited variant") {
  DSThemePreview {
    VStack(spacing: .spacingM) {
      Text(verbatim: "First").frame(maxWidth: .infinity, alignment: .leading).dsCard()
      Text(verbatim: "Second").frame(maxWidth: .infinity, alignment: .leading).dsCard()
      Text(verbatim: "Explicit").frame(maxWidth: .infinity, alignment: .leading).dsCard(.bordered)
    }
    .dsCardVariant(.elevated)
  }
}

#Preview("Cards on a grouped background") {
  DSThemePreview {
    VStack(spacing: .spacingM) {
      ForEach(DSCardVariant.allCases, id: \.self) { variant in
        Text(verbatim: "Card")
          .frame(maxWidth: .infinity, alignment: .leading)
          .dsCard(variant)
      }
    }
    .padding(.spacingM)
    .background(.dsGroupedBackground)
    .dsCardAppearance(.grouped)
  }
}
#endif
