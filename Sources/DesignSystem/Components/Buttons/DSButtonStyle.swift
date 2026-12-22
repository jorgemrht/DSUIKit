import SwiftUI

public struct DSButtonStyle: PrimitiveButtonStyle {
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle
  @Environment(\.dsTheme) private var theme

  let kind: DSButtonKind
  var tint: DSTint?
  var cornerStyle: DSCornerStyle?
  var isIconOnly = false

  public func makeBody(configuration: Configuration) -> some View {
    let resolvedTint = DSTint.resolved(tint, role: configuration.role, kind: kind)

    kind.styled(button(
      configuration,
      foreground: resolvedTint?.label(role: configuration.role, kind: kind, in: theme.colors)
    ))
      .tint(resolvedTint?.style)
      .buttonBorderShape(borderShape)
      .labelStyle(iconOnly: isIconOnly)
  }

  var keepsMinimumSize: Bool {
    isIconOnly && kind == .borderless
  }

  @ViewBuilder
  private func button(_ configuration: Configuration, foreground: Color?) -> some View {
    if keepsMinimumSize {
      Button(role: configuration.role, action: configuration.trigger) {
        configuration.label
          .frame(minWidth: .controlSizeS, minHeight: .controlSizeS)
          .contentShape(.rect)
      }
    } else if let foreground {
      Button(role: configuration.role, action: configuration.trigger) {
        configuration.label
          .modifier(DSEnabledForeground(color: foreground))
      }
    } else {
      Button(configuration)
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

  /// visionOS fills every button that has a border with the tint, so there the tint is what sets a prominent button
  /// apart: Apple's `.bordered` and `.borderedProminent` draw the same.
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

  static var dsFAB: Self {
    .dsFAB()
  }

  static func dsFAB(tint: some ShapeStyle = DSAutomaticShapeStyle()) -> Self {
    .init(kind: .prominent, tint: DSTint(tint), isIconOnly: true)
  }

  static var dsGlassFAB: Self {
    .dsGlassFAB()
  }

  static func dsGlassFAB(tint: some ShapeStyle = DSAutomaticShapeStyle()) -> Self {
    .init(kind: .glassProminent, tint: DSTint(tint), isIconOnly: true)
  }
}

#if DEBUG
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
      Button {} label: { Text(verbatim: "Disabled") }
        .buttonStyle(.dsPrimary)
        .disabled(true)
    }
  }
}
#endif
