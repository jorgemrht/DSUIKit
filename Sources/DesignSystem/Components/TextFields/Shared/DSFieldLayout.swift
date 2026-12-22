import SwiftUI

struct DSFieldLayout<Field: View, Support: View>: View {
  @Environment(\.isEnabled) private var isEnabled

  let title: LocalizedStringResource?
  let state: DSTextFieldState
  let appearance: DSTextFieldAppearance
  @ViewBuilder let field: Field
  @ViewBuilder let support: Support

  var body: some View {
    VStack(alignment: .leading, spacing: .spacingXXXS) {
      if let title {
        Text(title)
          .font(.subheadline)
          .foregroundStyle(appearance.labelColor(state: state, isEnabled: isEnabled))
          .accessibilityHidden(true)
      }

      field

      support
    }
  }
}

struct DSNativeTextFieldStyle: ViewModifier {
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle
  @Environment(\.isEnabled) private var isEnabled

  let variant: DSTextFieldVariant
  let cornerStyle: DSCornerStyle?
  let appearance: DSTextFieldAppearance
  let state: DSTextFieldState

  func body(content: Content) -> some View {
    styled(content)
      .tint(appearance.tintColor(state: state))
      .foregroundStyle(appearance.contentColor(isEnabled: isEnabled))
  }

  @ViewBuilder
  private func styled(_ content: Content) -> some View {
    switch variant {
    case .automatic:
      content.textFieldStyle(.automatic)
    case .plain:
      content.textFieldStyle(.plain)
    case .bordered:
      if let shape = (cornerStyle ?? inheritedCornerStyle)?.textInputBorderShape {
        content
          .textFieldStyle(.bordered)
          .textInputBorderShape(shape)
      } else {
        content.textFieldStyle(.bordered)
      }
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
