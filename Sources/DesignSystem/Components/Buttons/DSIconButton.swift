import SwiftUI

public struct DSIconButtonStyle: ButtonStyle {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.accessibilityShowBorders) private var showsBorders
  @Environment(\.controlSize) private var controlSize

  private let prominence: DSIconButtonProminence
  private let size: DSButtonSize?
  private let appearance: DSButtonAppearance?
  private let customSize: CGFloat?
  private let customFont: Font?

  public init(
    prominence: DSIconButtonProminence = .plain,
    size: DSButtonSize? = nil,
    appearance: DSButtonAppearance? = nil,
    customSize: CGFloat? = nil,
    customFont: Font? = nil
  ) {
    self.prominence = prominence
    self.size = size
    self.appearance = appearance
    self.customSize = customSize
    self.customFont = customFont
  }

  public func makeBody(configuration: Configuration) -> some View {
    let appearance = appearance ?? prominence.appearance(isDestructive: configuration.role == .destructive)
    let visualState = appearance.visualState(
      isEnabled: isEnabled,
      isPressed: configuration.isPressed,
      showsBorders: showsBorders
    )

    let size = size ?? DSButtonSize(controlSize)

    DSCircularButtonLabel(
      label: configuration.label,
      variant: .icon,
      size: size,
      foreground: visualState.foreground,
      customDiameter: customSize,
      customFont: customFont
    )
    .modifier(DSButtonSurface(visualState: visualState, shape: Circle()))
    .modifier(DSHitTarget(minimum: customSize == nil ? size.hitTarget : 0))
  }
}

public extension ButtonStyle where Self == DSIconButtonStyle {
  static var dsIcon: Self {
    .init()
  }

  static func dsIcon(
    prominence: DSIconButtonProminence = .plain,
    size: DSButtonSize? = nil,
    appearance: DSButtonAppearance? = nil,
    customSize: CGFloat? = nil,
    customFont: Font? = nil
  ) -> Self {
    .init(
      prominence: prominence,
      size: size,
      appearance: appearance,
      customSize: customSize,
      customFont: customFont
    )
  }
}

public struct DSIconButton: View {
  private let title: LocalizedStringResource
  private let systemSymbol: DSSystemSymbol
  private let style: DSIconButtonStyle
  private let isEnabled: Bool
  private let role: ButtonRole?
  private let action: @MainActor () -> Void

  public init(
    _ title: LocalizedStringResource,
    systemSymbol: DSSystemSymbol,
    prominence: DSIconButtonProminence = .plain,
    size: DSButtonSize? = nil,
    appearance: DSButtonAppearance? = nil,
    customSize: CGFloat? = nil,
    customFont: Font? = nil,
    isEnabled: Bool = true,
    role: ButtonRole? = nil,
    action: @escaping @MainActor () -> Void
  ) {
    self.title = title
    self.systemSymbol = systemSymbol
    style = DSIconButtonStyle(
      prominence: prominence,
      size: size,
      appearance: appearance,
      customSize: customSize,
      customFont: customFont
    )
    self.isEnabled = isEnabled
    self.role = role
    self.action = action
  }

  public var body: some View {
    Button(title, systemSymbol: systemSymbol, role: role, action: action)
      .buttonStyle(style)
      .disabled(!isEnabled)
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let search = Self("magnifyingglass")
}

#Preview("Icon plain") {
  DSThemePreview {
    DSIconButton("Search", systemSymbol: .search) {}
  }
}

#Preview("Icon bordered") {
  DSThemePreview {
    DSIconButton("Search", systemSymbol: .search, prominence: .bordered) {}
  }
}

#Preview("Icon primary") {
  DSThemePreview {
    DSIconButton("Search", systemSymbol: .search, prominence: .primary) {}
  }
}

#Preview("Icon disabled") {
  DSThemePreview {
    DSIconButton("Search", systemSymbol: .search, isEnabled: false) {}
  }
}
#endif
