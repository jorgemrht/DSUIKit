import SwiftUI

struct DSFieldLayout<Field: View, Support: View>: View {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle

  let title: LocalizedStringResource?
  let variant: DSTextFieldVariant
  let state: DSTextFieldState
  let cornerStyle: DSCornerStyle?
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
        .background {
          TextFieldBackground(
            variant: variant,
            state: state,
            appearance: appearance,
            cornerStyle: DSCornerStyle.resolved(
              cornerStyle,
              inherited: inheritedCornerStyle,
              default: .fixed(.cornerRadiusM)
            )
          )
        }

      support
    }
  }
}

private struct TextFieldBackground: View {
  @Environment(\.isEnabled) private var isEnabled

  let variant: DSTextFieldVariant
  let state: DSTextFieldState
  let appearance: DSTextFieldAppearance
  let cornerStyle: DSCornerStyle

  var body: some View {
    let outline = appearance.outlineColor(
      state: state,
      isEnabled: isEnabled,
      variant: variant
    )

    switch variant {
    case .plain:
      Color.clear

    case .tinted:
      DSCornerSurface(cornerStyle: cornerStyle, fill: appearance.containerColor(isEnabled: isEnabled))
        .overlay(alignment: .bottom) {
          Rectangle()
            .fill(outline)
            .frame(height: state.lineWidth)
        }

    case .bordered:
      DSCornerSurface(
        cornerStyle: cornerStyle,
        fill: appearance.outlinedContainer,
        outline: outline,
        lineWidth: state.lineWidth
      )

    case .underlined:
      Rectangle()
        .fill(outline)
        .frame(height: state.lineWidth)
        .frame(maxHeight: .infinity, alignment: .bottom)
    }
  }
}
