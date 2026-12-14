import SwiftUI

struct DSFieldLayout<Field: View, Support: View>: View {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle

  let title: LocalizedStringResource?
  let variant: DSTextFieldVariant
  let state: DSTextFieldState
  let cornerStyle: DSCornerStyle?
  var capsuleRadius: CGFloat?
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
            cornerStyle: resolvedCornerStyle
          )
        }

      support
    }
  }

  private var resolvedCornerStyle: DSCornerStyle {
    let style = DSCornerStyle.resolved(cornerStyle, inherited: inheritedCornerStyle, default: .fixed(.cornerRadiusM))
    guard case .capsule = style, let capsuleRadius else { return style }
    return .fixed(capsuleRadius)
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
      #if os(tvOS)
      if state == .focused {
        underline(outline)
      }
      #else
      Color.clear
      #endif

    case .tinted:
      DSCornerSurface(cornerStyle: cornerStyle, fill: appearance.containerColor(isEnabled: isEnabled))
        .overlay(alignment: .bottom) {
          line(outline)
        }

    case .bordered:
      DSCornerSurface(
        cornerStyle: cornerStyle,
        fill: appearance.borderedContainer,
        outline: outline,
        lineWidth: state.lineWidth
      )

    case .underlined:
      underline(outline)
    }
  }

  private func line(_ color: DSAppearanceColor) -> some View {
    Rectangle()
      .fill(color)
      .frame(height: state.lineWidth)
  }

  private func underline(_ color: DSAppearanceColor) -> some View {
    line(color)
      .frame(maxHeight: .infinity, alignment: .bottom)
  }
}
