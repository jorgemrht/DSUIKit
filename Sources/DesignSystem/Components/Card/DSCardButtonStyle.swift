import SwiftUI

public struct DSCardButtonStyle: PrimitiveButtonStyle {
  let variant: DSCardVariant?
  let cornerStyle: DSCornerStyle?
  let padding: CGFloat
  let appearance: DSCardAppearance?
  let showsBorder: Bool

  public func makeBody(configuration: Configuration) -> some View {
    #if os(tvOS)
    Button(role: configuration.role, action: configuration.trigger) {
      configuration.label
        .padding(padding)
    }
    .buttonStyle(.card)
    #else
    Button(configuration)
      .buttonStyle(DSCardSurfaceButtonStyle(card: self))
    #endif
  }

  static func opacity(isEnabled: Bool, isPressed: Bool, isGlass: Bool) -> Double {
    guard isEnabled else { return .opacityDisabledControl }
    return isPressed && !isGlass ? .opacityPressedContent : 1
  }
}

#if !os(tvOS)
private struct DSCardSurfaceButtonStyle: ButtonStyle {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.dsCardVariant) private var inheritedVariant
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle

  let card: DSCardButtonStyle

  func makeBody(configuration: Configuration) -> some View {
    let isGlass = (card.variant ?? inheritedVariant) == .glass

    configuration.label
      .dsCard(
        card.variant,
        cornerStyle: card.cornerStyle,
        padding: card.padding,
        appearance: card.appearance,
        showsBorder: card.showsBorder,
        isInteractive: true
      )
      .opacity(DSCardButtonStyle.opacity(isEnabled: isEnabled, isPressed: configuration.isPressed, isGlass: isGlass))
      .contentShape(.rect)
      #if os(visionOS)
      .dsFocusEffect(DSCornerStyle.resolved(card.cornerStyle, inherited: inheritedCornerStyle, default: .card).shape)
      #endif
  }
}
#endif

public extension PrimitiveButtonStyle where Self == DSCardButtonStyle {
  static var dsCard: Self {
    .dsCard()
  }

  static func dsCard(
    _ variant: DSCardVariant? = nil,
    cornerStyle: DSCornerStyle? = nil,
    padding: CGFloat = .spacingM,
    appearance: DSCardAppearance? = nil,
    showsBorder: Bool = false
  ) -> Self {
    .init(
      variant: variant,
      cornerStyle: cornerStyle,
      padding: padding,
      appearance: appearance,
      showsBorder: showsBorder
    )
  }
}

#if DEBUG
#Preview("Card buttons") {
  DSThemePreview {
    VStack(spacing: .spacingM) {
      ForEach(DSCardVariant.allCases, id: \.self) { variant in
        Button {} label: {
          Text(verbatim: "Card button")
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.dsCard(variant))
      }
    }
  }
}
#endif
