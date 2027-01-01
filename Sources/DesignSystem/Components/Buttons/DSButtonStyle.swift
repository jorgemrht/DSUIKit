import SwiftUI

public struct DSButtonStyle: PrimitiveButtonStyle {
  @Environment(\.dsBusy) private var busy
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle
  @Environment(\.dsTheme) private var theme
  @Environment(\.prominentLabelNeedsContrast) private var needsContrast
  #if os(macOS)
  @Environment(\.controlSize) private var controlSize
  #endif

  let kind: DSButtonKind
  var tint: DSTint?
  var cornerStyle: DSCornerStyle?
  var isIconOnly = false

  public func makeBody(configuration: Configuration) -> some View {
    let kind = drawnKind(role: configuration.role)
    let resolvedTint = DSTint.resolved(tint, role: configuration.role, kind: kind, in: theme.colors)

    kind.styled(button(configuration, kind: kind, tint: resolvedTint))
      .tint(resolvedTint?.style)
      .buttonBorderShape(borderShape)
      .labelStyle(iconOnly: isIconOnly)
      .dsAnimation(.default, value: busy?.isShown)
      .transformEnvironment(\.isEnabled) { isEnabled in
        if let busy, busy.isBusy {
          isEnabled = busy.isEnabled
        }
      }
  }

  var keepsMinimumSize: Bool {
    isIconOnly && kind == .borderless
  }

  func drawnKind(role: ButtonRole?) -> DSButtonKind {
    #if os(visionOS)
    keepsMinimumSize && role == .destructive ? .bordered : kind
    #else
    kind
    #endif
  }

  @ViewBuilder
  private func button(_ configuration: Configuration, kind: DSButtonKind, tint: DSTint?) -> some View {
    let foreground = DSTint.label(
      of: tint,
      role: configuration.role,
      kind: kind,
      in: theme.colors,
      needsContrast: needsContrast
    )

    #if os(visionOS)
    if configuration.role == .destructive {
      Button(role: configuration.role, action: action(configuration)) {
        if kind == .borderless {
          label(configuration)
            .modifier(DSBorderlessDestructiveLabel(symbolStyle: tint?.style))
        } else {
          label(configuration)
            .modifier(DSEnabledForeground(color: foreground, kind: kind))
        }
      }
      .frame(minWidth: minimumSize, minHeight: minimumSize)
    } else if keepsMinimumSize {
      iconButton(configuration)
    } else {
      systemButton(configuration)
        .modifier(DSEnabledForeground(color: foreground, kind: kind))
    }
    #else
    if kind == .borderless, configuration.role == .destructive {
      borderlessDestructiveButton(configuration, tint: tint)
    } else if keepsMinimumSize {
      iconButton(configuration)
    } else if kind == .bordered {
      systemButton(configuration)
        .modifier(DSEnabledForeground(color: foreground, kind: kind))
    } else {
      Button(role: configuration.role, action: action(configuration)) {
        label(configuration)
          .modifier(DSEnabledForeground(color: foreground, kind: kind))
      }
    }
    #endif
  }

  #if !os(visionOS)
  private func borderlessDestructiveButton(_ configuration: Configuration, tint: DSTint?) -> some View {
    let button = Group {
      if keepsMinimumSize {
        iconButton(configuration)
      } else {
        systemButton(configuration)
      }
    }
    #if os(macOS)
    return button
    #else
    return button.modifier(DSEnabledForeground(color: tint?.destructiveLabel(in: theme.colors), kind: kind))
    #endif
  }
  #endif

  @ViewBuilder
  private func systemButton(_ configuration: Configuration) -> some View {
    if busy == nil, symbolSize == nil {
      Button(configuration)
    } else {
      Button(role: configuration.role, action: action(configuration)) {
        label(configuration)
      }
    }
  }

  private func label(_ configuration: Configuration) -> some View {
    configuration.label
      .modifier(DSBusyLabel(busy: busy))
      .frame(minWidth: symbolSize, minHeight: symbolSize)
  }

  private var symbolSize: CGFloat? {
    #if os(macOS)
    guard isIconOnly, !keepsMinimumSize else { return nil }
    return controlSize <= .small ? 14 : 16
    #else
    nil
    #endif
  }

  private func action(_ configuration: Configuration) -> @MainActor () -> Void {
    {
      guard busy?.isBusy != true else { return }
      configuration.trigger()
    }
  }

  private var minimumSize: CGFloat? {
    keepsMinimumSize ? .controlSizeS : nil
  }

  private func iconButton(_ configuration: Configuration) -> some View {
    Button(role: configuration.role, action: action(configuration)) {
      label(configuration)
        .frame(minWidth: minimumSize, minHeight: minimumSize)
        .modifier(DSRequestedBorder())
        .contentShape(.rect)
    }
  }

  private var borderShape: ButtonBorderShape {
    if isIconOnly {
      return .circle
    }
    return (cornerStyle ?? inheritedCornerStyle)?.buttonBorderShape ?? .automatic
  }
}

extension DSColorTheme {
  func prominentLabel(on family: DSColorFamily?, _ kind: DSButtonKind) -> Color? {
    guard kind.fillsWithTint, let family else { return nil }
    return colors(of: family).prominentLabel
  }
}

enum DSButtonKind: CaseIterable {
  case prominent
  case bordered
  case borderless
  case glass
  case glassProminent

  var isProminent: Bool {
    self == .prominent || self == .glassProminent
  }

  var isGlass: Bool {
    self == .glass || self == .glassProminent
  }

  var fillsWithTint: Bool {
    #if os(visionOS)
    self != .borderless
    #else
    isProminent
    #endif
  }

  @MainActor
  @ViewBuilder
  func styled(_ button: some View) -> some View {
    switch self {
    case .prominent:
      button.buttonStyle(.borderedProminent)
    case .bordered:
      button.buttonStyle(.bordered)
    case .borderless:
      button.buttonStyle(.borderless)
    case .glass:
      #if os(visionOS)
      button.buttonStyle(.bordered)
      #else
      button.buttonStyle(.glass)
      #endif
    case .glassProminent:
      #if os(visionOS)
      button.buttonStyle(.borderedProminent)
      #else
      button.buttonStyle(.glassProminent)
      #endif
    }
  }
}

private extension View {
  @ViewBuilder
  func labelStyle(iconOnly: Bool) -> some View {
    if iconOnly {
      labelStyle(.iconOnly)
    } else {
      self
    }
  }
}

public extension PrimitiveButtonStyle where Self == DSButtonStyle {
  static var dsPrimary: Self {
    .dsPrimary()
  }

  static func dsPrimary(tint: some ShapeStyle = DSAutomaticShapeStyle(), cornerStyle: DSCornerStyle? = nil) -> Self {
    .init(kind: .prominent, tint: DSTint(tint), cornerStyle: cornerStyle)
  }

  static var dsSecondary: Self {
    .dsSecondary()
  }

  static func dsSecondary(tint: some ShapeStyle = DSAutomaticShapeStyle(), cornerStyle: DSCornerStyle? = nil) -> Self {
    .init(kind: .bordered, tint: DSTint(tint), cornerStyle: cornerStyle)
  }

  static var dsTertiary: Self {
    .dsTertiary()
  }

  static func dsTertiary(tint: some ShapeStyle = DSAutomaticShapeStyle()) -> Self {
    .init(kind: .borderless, tint: DSTint(tint))
  }

  static var dsGlass: Self {
    .dsGlass()
  }

  static func dsGlass(tint: some ShapeStyle = DSAutomaticShapeStyle(), cornerStyle: DSCornerStyle? = nil) -> Self {
    .init(kind: .glass, tint: DSTint(tint), cornerStyle: cornerStyle)
  }

  static var dsGlassProminent: Self {
    .dsGlassProminent()
  }

  static func dsGlassProminent(
    tint: some ShapeStyle = DSAutomaticShapeStyle(),
    cornerStyle: DSCornerStyle? = nil
  ) -> Self {
    .init(kind: .glassProminent, tint: DSTint(tint), cornerStyle: cornerStyle)
  }

  static var dsIcon: Self {
    .dsIcon()
  }

  static func dsIcon(
    hierarchy: DSButtonHierarchy = .tertiary,
    tint: some ShapeStyle = DSAutomaticShapeStyle()
  ) -> Self {
    .init(kind: hierarchy.kind, tint: DSTint(tint), isIconOnly: true)
  }

  static var dsGlassIcon: Self {
    .dsGlassIcon()
  }

  static func dsGlassIcon(
    hierarchy: DSButtonHierarchy = .tertiary,
    tint: some ShapeStyle = DSAutomaticShapeStyle()
  ) -> Self {
    .init(kind: hierarchy.glassKind, tint: DSTint(tint), isIconOnly: true)
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let trash = Self("trash")
}

#Preview("Buttons") {
  DSThemePreview {
    VStack(spacing: .spacingS) {
      Button {} label: { Text(verbatim: "Primary") }
        .buttonStyle(.dsPrimary)
      Button {} label: { Text(verbatim: "Secondary") }
        .buttonStyle(.dsSecondary)
      Button {} label: { Text(verbatim: "Tertiary") }
        .buttonStyle(.dsTertiary)
      Button {} label: { Text(verbatim: "Glass") }
        .buttonStyle(.dsGlass)
      Button {} label: { Text(verbatim: "Glass prominent") }
        .buttonStyle(.dsGlassProminent)
      Button(role: .destructive) {} label: { Text(verbatim: "Delete") }
        .buttonStyle(.dsPrimary)
      Button(role: .destructive) {} label: { Text(verbatim: "Delete") }
        .buttonStyle(.dsSecondary)
      Button(role: .destructive) {} label: { Text(verbatim: "Delete") }
        .buttonStyle(.dsGlass)
      Button(role: .destructive) {} label: {
        Label { Text(verbatim: "Delete") } icon: { Image(systemSymbol: .trash) }
      }
      .buttonStyle(.dsTertiary)
      Button {} label: { Text(verbatim: "Disabled") }
        .buttonStyle(.dsPrimary)
        .disabled(true)
    }
  }
}
#endif
