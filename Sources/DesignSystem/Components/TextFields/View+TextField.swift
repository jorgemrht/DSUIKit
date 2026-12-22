import SwiftUI

public enum DSTextFieldVariant: Sendable, CaseIterable {
  case automatic
  case plain
  /// Apple's `.bordered`. On tvOS and watchOS, where Apple's draws nothing, it is `.automatic`, which already has a
  /// background.
  case bordered
}

public extension EnvironmentValues {
  @Entry var dsTextFieldVariant: DSTextFieldVariant = .automatic
}

public extension View {
  func dsTextFieldVariant(_ variant: DSTextFieldVariant) -> some View {
    environment(\.dsTextFieldVariant, variant)
  }

  /// Styles a `TextField` or `SecureField` with one of Apple's text field styles and puts a title, a message and
  /// accessories around it.
  ///
  /// - Parameter cornerStyle: The shape of the field's border. It shows only on macOS: on the other platforms Apple's
  ///   styles do not follow `textInputBorderShape(_:)`. `fixed` and `concentric` are the system's rounded rectangle,
  ///   which takes no radius.
  func dsTextField(
    _ variant: DSTextFieldVariant? = nil,
    title: LocalizedStringResource? = nil,
    message: LocalizedStringResource? = nil,
    systemSymbol: DSSystemSymbol? = nil,
    accessory: DSTextFieldAccessory? = nil,
    state: DSTextFieldState = .normal,
    errorAnnouncement: LocalizedStringResource? = nil,
    cornerStyle: DSCornerStyle? = nil,
    appearance: DSTextFieldAppearance = .default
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
    let resolvedState = state.resolved(in: fieldContext)
    let isEditing = fieldContext.isFocused(local: isFocused)
    let validationMessage = fieldContext.validationMessage

    DSFieldLayout(title: title, state: resolvedState, appearance: appearance) {
      HStack(spacing: .spacingXXS) {
        if let systemSymbol {
          Image(systemSymbol: systemSymbol)
            .foregroundStyle(appearance.accessoryColor(isEnabled: isEnabled))
            .accessibilityHidden(true)
        }

        field(content, variant: variant, state: resolvedState)

        if let accessory {
          DSTextFieldAccessoryView(accessory: accessory, appearance: appearance, isFocused: isEditing)
        }
      }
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

  private func field(_ content: Content, variant: DSTextFieldVariant, state: DSTextFieldState) -> some View {
    content
      .modifier(DSNativeTextFieldStyle(
        variant: variant,
        cornerStyle: cornerStyle,
        appearance: appearance,
        state: state
      ))
      .accessibilityLabel(title.map { Text($0) } ?? Text(verbatim: ""), isEnabled: title != nil)
      #if os(macOS)
      .transformEnvironment(\.labelsVisibility) { visibility in
        if title != nil {
          visibility = .hidden
        }
      }
      #endif
      .modifier(DSErrorHint(
        errorAnnouncement: errorAnnouncement,
        message: fieldContext.validationMessage ?? message,
        state: state
      ))
      .focused($isFocused)
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let envelope = Self("envelope")
}

#Preview("Text fields") {
  @Previewable @State var text = ""

  DSThemePreview {
    VStack(spacing: .spacingM) {
      TextField(text: $text) { Text(verbatim: "Email") }
        .dsTextField(.automatic, title: "Automatic", message: "Help")
      TextField(text: $text) { Text(verbatim: "Email") }
        .dsTextField(.bordered, title: "Bordered", systemSymbol: .envelope)
      TextField(text: $text) { Text(verbatim: "Email") }
        .dsTextField(.bordered, title: "Error", message: "Error", state: .error)
      TextField(text: $text) { Text(verbatim: "Email") }
        .dsTextField(.plain, title: "Plain")
        .disabled(true)
    }
  }
}
#endif
