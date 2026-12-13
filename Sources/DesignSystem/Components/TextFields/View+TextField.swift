import SwiftUI

public enum DSTextFieldVariant: Sendable, CaseIterable {
  case plain
  case tinted
  case bordered
  case underlined
}

public extension EnvironmentValues {
  @Entry var dsTextFieldVariant: DSTextFieldVariant = .plain
}

public extension View {
  func dsTextFieldVariant(_ variant: DSTextFieldVariant) -> some View {
    environment(\.dsTextFieldVariant, variant)
  }

  func dsTextField(
    _ variant: DSTextFieldVariant? = nil,
    title: LocalizedStringResource? = nil,
    message: LocalizedStringResource? = nil,
    systemSymbol: DSSystemSymbol? = nil,
    accessory: DSTextFieldAccessory? = nil,
    state: DSTextFieldState = .normal,
    errorAnnouncement: LocalizedStringResource? = nil,
    cornerStyle: DSCornerStyle? = nil,
    appearance: DSTextFieldAppearance = .standard
  ) -> some View {
    modifier(
      DSTextFieldModifier(
        variant: variant,
        title: title,
        message: message,
        systemSymbol: systemSymbol,
        accessory: accessory,
        state: state,
        errorAnnouncement: errorAnnouncement,
        cornerStyle: cornerStyle,
        appearance: appearance
      )
    )
  }
}

private struct DSTextFieldModifier: ViewModifier {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.dsTextFieldVariant) private var inheritedVariant
  @Environment(\.dsFieldContext) private var fieldContext
  @FocusState private var isFocused: Bool
  @ScaledMetric(relativeTo: .body) private var compactHeight: CGFloat = .controlSizeS
  @ScaledMetric(relativeTo: .body) private var regularHeight: CGFloat = .controlSizeS + .spacingXXS

  let variant: DSTextFieldVariant?
  let title: LocalizedStringResource?
  let message: LocalizedStringResource?
  let systemSymbol: DSSystemSymbol?
  let accessory: DSTextFieldAccessory?
  let state: DSTextFieldState
  let errorAnnouncement: LocalizedStringResource?
  let cornerStyle: DSCornerStyle?
  let appearance: DSTextFieldAppearance

  func body(content: Content) -> some View {
    let variant = variant ?? inheritedVariant
    let resolvedState = state.resolved(isFocused: isFocused, in: fieldContext)
    let isEditing = fieldContext.isFocused(local: isFocused)
    let validationMessage = fieldContext.validationMessage

    DSFieldLayout(
      title: title,
      variant: variant,
      state: resolvedState,
      cornerStyle: cornerStyle,
      appearance: appearance
    ) {
      HStack(spacing: .spacingXXS) {
        if let systemSymbol {
          Image(systemSymbol: systemSymbol)
            .foregroundStyle(appearance.promptColor(isEnabled: isEnabled))
            .accessibilityHidden(true)
        }

        field(content)

        if let accessory {
          DSTextFieldAccessoryView(accessory: accessory, appearance: appearance, isFocused: isEditing)
        }
      }
      .padding(.horizontal, horizontalPadding(variant))
      .frame(maxWidth: .infinity, minHeight: minHeight(variant), alignment: .leading)
    } support: {
      TextFieldSupportText(
        message: validationMessage ?? message,
        errorAnnouncement: errorAnnouncement,
        state: resolvedState,
        appearance: appearance
      )
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func field(_ content: Content) -> some View {
    let field = content
      .textFieldStyle(.plain)
      .font(.body)
      .foregroundStyle(appearance.contentColor(isEnabled: isEnabled))

    return field
      .accessibilityLabel(title.map { Text($0) } ?? Text(verbatim: ""), isEnabled: title != nil)
      .focused($isFocused)
  }

  private func horizontalPadding(_ variant: DSTextFieldVariant) -> CGFloat {
    switch variant {
    case .plain, .underlined:
      0
    case .tinted, .bordered:
      .spacingS
    }
  }

  private func minHeight(_ variant: DSTextFieldVariant) -> CGFloat {
    switch variant {
    case .plain, .underlined:
      compactHeight
    case .tinted, .bordered:
      regularHeight
    }
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let envelope = Self("envelope")
}

#Preview("Text input plain") {
  @Previewable @State var text = ""

  DSThemePreview {
    TextField("Email", text: $text)
      .dsTextField(.plain, title: "Email", message: "Help")
  }
}

#Preview("Text input tinted") {
  @Previewable @State var text = "dev@example.com"

  DSThemePreview {
    TextField("Email", text: $text)
      .dsTextField(.tinted, title: "Tinted", systemSymbol: .envelope)
  }
}

#Preview("Text input bordered error") {
  @Previewable @State var text = "dev@example.com"

  DSThemePreview {
    TextField("Email", text: $text)
      .dsTextField(.bordered, title: "Bordered", message: "Error", state: .error)
  }
}

#Preview("Text input underlined disabled") {
  @Previewable @State var text = "dev@example.com"

  DSThemePreview {
    TextField("Email", text: $text)
      .dsTextField(.underlined, title: "Underlined")
      .disabled(true)
  }
}
#endif
