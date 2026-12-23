import SwiftUI

struct DSFieldLayout<Field: View, Support: View>: View {
  @Environment(\.isEnabled) private var isEnabled

  let title: LocalizedStringResource?
  let state: DSTextFieldState
  let appearance: DSTextFieldAppearance
  let hasMessage: Bool
  @ViewBuilder let field: Field
  @ViewBuilder let support: Support

  var body: some View {
    VStack(alignment: .leading, spacing: .spacingXXXS) {
      if let title {
        Text(title)
          .foregroundStyle(appearance.titleColor(state: state, isEnabled: isEnabled))
          .modifier(DSErrorSymbol(isShown: state == .error && !hasMessage, color: appearance.error))
          .font(.subheadline)
          .accessibilityHidden(true)
      }

      field

      support
    }
    #if !os(tvOS) && !os(watchOS)
    .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
    #endif
  }
}

struct DSNativeTextFieldStyle: ViewModifier {
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle
  @Environment(\.dsTheme) private var theme
  @Environment(\.isEnabled) private var isEnabled

  let variant: DSTextFieldVariant
  let cornerStyle: DSCornerStyle?
  let appearance: DSTextFieldAppearance
  let state: DSTextFieldState

  func body(content: Content) -> some View {
    let color = appearance.contentColor(isEnabled: isEnabled, in: theme.colors)

    shaped(content)
      .tint(appearance.tintColor(state: state))
      .dsRestoresEnvironment(color == nil)
      .foregroundStyle(color.map { AnyShapeStyle($0) } ?? AnyShapeStyle(.clear))
      .dsSavesEnvironment()
  }

  private func shaped(_ content: Content) -> some View {
    let shape = (cornerStyle ?? inheritedCornerStyle)?.textInputBorderShape

    return styled(content)
      .dsRestoresEnvironment(shape == nil)
      .textInputBorderShape(shape ?? .automatic)
      .dsSavesEnvironment()
  }

  @ViewBuilder
  private func styled(_ content: Content) -> some View {
    switch variant {
    case .automatic:
      content.textFieldStyle(.automatic)
    case .plain:
      #if os(watchOS)
      content.textFieldStyle(.automatic)
      #else
      content.textFieldStyle(.plain)
      #endif
    case .bordered:
      #if os(tvOS) || os(watchOS)
      content.textFieldStyle(.automatic)
      #else
      content.textFieldStyle(.bordered)
      #endif
    }
  }
}

extension DSCornerStyle {
  var textInputBorderShape: TextInputBorderShape {
    switch self {
    case .capsule: .capsule
    case .fixed, .concentric: .roundedRectangle
    }
  }
}
