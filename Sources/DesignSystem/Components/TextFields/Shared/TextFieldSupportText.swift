import SwiftUI

struct TextFieldSupportText: View {
  let message: LocalizedStringResource?
  let errorAnnouncement: LocalizedStringResource?
  let state: DSTextFieldState
  let appearance: DSTextFieldAppearance

  @Environment(\.isEnabled) private var isEnabled

  var body: some View {
    if let message {
      Text(message)
        .font(.caption)
        .foregroundStyle(appearance.supportColor(state: state, isEnabled: isEnabled))
        .accessibilityValue(errorAnnouncement ?? "", isEnabled: announcesError)
    }
  }

  private var announcesError: Bool {
    guard state == .error, let errorAnnouncement else { return false }
    return errorAnnouncement != message
  }
}

struct DSErrorHint: ViewModifier {
  let errorAnnouncement: LocalizedStringResource?
  let message: LocalizedStringResource?
  let state: DSTextFieldState

  func body(content: Content) -> some View {
    let hint = Self.hint(errorAnnouncement: errorAnnouncement, message: message, state: state)

    content.accessibilityHint(Text(hint ?? ""), isEnabled: hint != nil)
  }

  static func hint(
    errorAnnouncement: LocalizedStringResource?,
    message: LocalizedStringResource?,
    state: DSTextFieldState
  ) -> LocalizedStringResource? {
    state == .error && message == nil ? errorAnnouncement : nil
  }
}
