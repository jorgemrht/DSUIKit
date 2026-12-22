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
    showsBorder: Bool = false,
    isInteractive: Bool = false
  ) -> some View {
    DSCard(
      content: self,
      variant: variant,
      cornerStyle: cornerStyle,
      padding: padding,
      appearance: appearance,
      showsBorder: showsBorder,
      isInteractive: isInteractive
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
  let isInteractive: Bool

  var body: some View {
    let variant = variant ?? inheritedVariant
    let appearance = appearance ?? inheritedAppearance ?? .default
    let cornerStyle = DSCornerStyle.resolved(
      cornerStyle,
      inherited: inheritedCornerStyle,
      default: .card
    )
    let isGlass = variant == .glass
    let border = appearance.borderColor(for: variant, showsBorder: showsBorder)

    content
      .padding(padding)
      .modifier(DSCornerClip(cornerStyle: cornerStyle))
      .background {
        if !isGlass {
          DSCornerSurface(
            cornerStyle: cornerStyle,
            fill: appearance.containerColor(for: variant),
            outline: border,
            shadow: appearance.shadow(for: variant)
          )
        }
      }
      .dsGlassSurface(
        cornerStyle,
        isShown: isGlass,
        tint: appearance.glassTint?.color,
        isInteractive: isInteractive
      )
      .overlay {
        if isGlass, let border {
          cornerStyle.border(border, style: StrokeStyle(lineWidth: 1))
        }
      }
  }
}

private extension View {
  func dsGlassSurface(
    _ cornerStyle: DSCornerStyle,
    isShown: Bool,
    tint: Color?,
    isInteractive: Bool
  ) -> some View {
    #if os(visionOS)
    glassBackgroundEffect(in: cornerStyle.glassShape, displayMode: isShown ? .always : .never)
    #elseif os(macOS)
    Group(subviews: self) { cards in
      ForEach(cards) { card in
        ZStack {
          Group(subviews: card) { content in
            if isShown {
              content.glassEffect(.regular.tint(tint).interactive(isInteractive), in: cornerStyle.shape)
            } else {
              content
            }
          }
        }
      }
    }
    #else
    glassEffect(isShown ? .regular.tint(tint).interactive(isInteractive) : .identity, in: cornerStyle.shape)
    #endif
  }
}

#if os(visionOS)
private extension DSCornerStyle {
  var glassShape: RoundedRectangle {
    switch self {
    case .capsule: RoundedRectangle(cornerRadius: .greatestFiniteMagnitude, style: .circular)
    case let .fixed(radius): RoundedRectangle(cornerRadius: radius)
    case let .concentric(minimum): RoundedRectangle(cornerRadius: minimum)
    }
  }
}
#endif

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
