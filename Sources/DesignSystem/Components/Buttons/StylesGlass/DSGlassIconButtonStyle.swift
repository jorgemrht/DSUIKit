import SwiftUI

#if !os(visionOS)

public struct DSGlassIconButtonStyle: ButtonStyle {
  @Environment(\.isEnabled) private var isEnabled

  private let prominence: DSIconButtonProminence
  private let size: DSButtonSize?
  private let appearance: DSButtonAppearance?

  public init(
    prominence: DSIconButtonProminence = .plain,
    size: DSButtonSize? = nil,
    appearance: DSButtonAppearance? = nil
  ) {
    self.prominence = prominence
    self.size = size
    self.appearance = appearance
  }

  public func makeBody(configuration: Configuration) -> some View {
    let appearance = appearance ?? prominence.glassAppearance(isDestructive: configuration.role == .destructive)
    let visualState = appearance.visualState(isEnabled: isEnabled, isPressed: false)

    DSCircularButtonLabel(
      label: configuration.label,
      variant: .glassIcon,
      size: size,
      foreground: visualState.foreground,
      fontWeight: .medium
    )
    .modifier(DSGlassButtonSurface(appearance: appearance, isEnabled: isEnabled))
    .modifier(DSHitTarget(minimum: .controlSizeS))
  }
}

public extension ButtonStyle where Self == DSGlassIconButtonStyle {
  static var dsGlassIcon: Self {
    .init()
  }

  static func dsGlassIcon(
    prominence: DSIconButtonProminence = .plain,
    size: DSButtonSize? = nil,
    appearance: DSButtonAppearance? = nil
  ) -> Self {
    .init(
      prominence: prominence,
      size: size,
      appearance: appearance
    )
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let search = Self("magnifyingglass")
}

#Preview("Glass icon plain") {
  DSThemePreview {
    Button("Search", systemSymbol: .search) {}
      .buttonStyle(.dsGlassIcon)
      .padding(.spacingXL)
      .background(.dsAccent.background)
  }
}

#Preview("Glass icon primary") {
  DSThemePreview {
    Button("Search", systemSymbol: .search) {}
      .buttonStyle(.dsGlassIcon(prominence: .primary))
      .padding(.spacingXL)
      .background(.dsAccent.background)
  }
}
#endif
#endif
