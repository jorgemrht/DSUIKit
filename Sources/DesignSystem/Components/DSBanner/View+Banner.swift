import SwiftUI

public extension View {
  func dsBanner(_ status: DSStatus) -> some View {
    modifier(DSBannerModifier(status: status))
  }
}

private struct DSBannerModifier: ViewModifier {
  @Environment(\.dsTheme) private var theme

  let status: DSStatus

  func body(content: Content) -> some View {
    content
      .dsBannerKeepsClearOfFold()
      .font(.body.weight(.semibold))
      .foregroundStyle(status.foreground)
      .background(status.background, ignoresSafeAreaEdges: Self.backgroundEdges)
      .background(DSStatus.surface(in: theme.colors), ignoresSafeAreaEdges: Self.backgroundEdges)
  }

  private static var backgroundEdges: Edge.Set {
    #if os(visionOS)
    .bottom
    #else
    [.bottom, .horizontal]
    #endif
  }
}

extension DSStatus {
  static func surface(in colors: DSColorTheme) -> DSAppearanceColor {
    #if os(visionOS)
    colors.setsBackground ? DSAppearanceColor(.dsBackground) : DSAppearanceColor(Material.bar)
    #else
    DSAppearanceColor(.dsBackground)
    #endif
  }

  func bannerSymbol(in colors: DSColorTheme) -> DSColorFamilyShapeStyle {
    #if os(visionOS)
    colors.setsBackground ? symbol : foreground
    #else
    symbol
    #endif
  }
}
