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
    shaped(content)
      .tint(appearance.tintColor(state: state))
      .foregroundStyle(appearance.contentColor(isEnabled: isEnabled))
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
      content.textFieldStyle(.plain)
    case .bordered:
      #if os(tvOS) || os(watchOS)
      // Apple's `.bordered` draws nothing on tvOS 27 and watchOS 27, not even the text.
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
