import SwiftUI

public struct DSButtonStyle: PrimitiveButtonStyle {
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle

  let kind: DSButtonKind
  let tint: AnyShapeStyle
  var cornerStyle: DSCornerStyle?
  var isIconOnly = false

  public func makeBody(configuration: Configuration) -> some View {
    kind.styled(Button(configuration))
      .tint(configuration.role == .destructive ? AnyShapeStyle(.dsError) : tint)
      .buttonBorderShape(borderShape)
      .labelStyle(iconOnly: isIconOnly)
  }

  private var borderShape: ButtonBorderShape {
    if isIconOnly {
      return .circle
    }
    return (cornerStyle ?? inheritedCornerStyle)?.buttonBorderShape ?? .automatic
  }
}

enum DSButtonKind: CaseIterable {
  case prominent
  case bordered
  case borderless
  case glass
  case glassProminent

  @MainActor
  @ViewBuilder
  func styled(_ button: Button<PrimitiveButtonStyleConfiguration.Label>) -> some View {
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

  static func dsPrimary(tint: some ShapeStyle = .dsAccent, cornerStyle: DSCornerStyle? = nil) -> Self {
    .init(kind: .prominent, tint: AnyShapeStyle(tint), cornerStyle: cornerStyle)
  }

  static var dsSecondary: Self {
    .dsSecondary()
  }

  static func dsSecondary(tint: some ShapeStyle = .dsAccent, cornerStyle: DSCornerStyle? = nil) -> Self {
    .init(kind: .bordered, tint: AnyShapeStyle(tint), cornerStyle: cornerStyle)
  }

  static var dsTertiary: Self {
    .dsTertiary()
  }

  static func dsTertiary(tint: some ShapeStyle = .dsAccent) -> Self {
    .init(kind: .borderless, tint: AnyShapeStyle(tint))
  }

  static var dsGlass: Self {
    .dsGlass()
  }

  static func dsGlass(tint: some ShapeStyle = .dsAccent, cornerStyle: DSCornerStyle? = nil) -> Self {
    .init(kind: .glass, tint: AnyShapeStyle(tint), cornerStyle: cornerStyle)
  }

  static var dsGlassProminent: Self {
    .dsGlassProminent()
  }

  static func dsGlassProminent(tint: some ShapeStyle = .dsAccent, cornerStyle: DSCornerStyle? = nil) -> Self {
    .init(kind: .glassProminent, tint: AnyShapeStyle(tint), cornerStyle: cornerStyle)
  }

  static var dsIcon: Self {
    .dsIcon()
  }

  static func dsIcon(prominence: DSIconButtonProminence = .plain, tint: some ShapeStyle = .dsAccent) -> Self {
    .init(kind: prominence.kind, tint: AnyShapeStyle(tint), isIconOnly: true)
  }

  static var dsGlassIcon: Self {
    .dsGlassIcon()
  }

  static func dsGlassIcon(prominence: DSIconButtonProminence = .plain, tint: some ShapeStyle = .dsAccent) -> Self {
    .init(kind: prominence.glassKind, tint: AnyShapeStyle(tint), isIconOnly: true)
  }

  static var dsFAB: Self {
    .dsFAB()
  }

  static func dsFAB(variant: DSFABVariant = .primaryContainer) -> Self {
    .init(kind: .prominent, tint: AnyShapeStyle(variant.tint), isIconOnly: true)
  }

  static var dsGlassFAB: Self {
    .dsGlassFAB()
  }

  static func dsGlassFAB(variant: DSFABVariant = .primaryContainer) -> Self {
    .init(kind: .glassProminent, tint: AnyShapeStyle(variant.tint), isIconOnly: true)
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
