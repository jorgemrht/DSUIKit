import SwiftUI

public extension View {
  func dsFieldMessage(
    _ result: DSValidationResult?,
    errorAnnouncement: LocalizedStringResource? = nil,
    appearance: DSTextFieldAppearance = .default
  ) -> some View {
    let message = result?.message
    let state = DSTextFieldState(result)

    return VStack(alignment: .leading, spacing: .spacingXXXS) {
      modifier(DSErrorHint(errorAnnouncement: errorAnnouncement, message: message, state: state))

      TextFieldSupportText(
        message: message,
        errorAnnouncement: errorAnnouncement,
        state: state,
        appearance: appearance
      )
    }
    #if !os(tvOS) && !os(watchOS)
    .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
    #endif
  }
}
