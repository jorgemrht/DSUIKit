import dsUIkit
import SwiftUI

struct TextAreaShowcase: View {
  private let maxLength = 120
  @State private var texts: [TextAreaSample: String] = [:]

  var body: some View {
    ShowcasePage {
      #if os(tvOS) || os(watchOS)
      Text(.textAreaUnavailable)
      #else
      states
      styles
      #endif
    }
  }

  #if !os(tvOS) && !os(watchOS)
  @ViewBuilder
  private var states: some View {
    ShowcaseGroup(title: .textAreaGroupCharacterCount) {
      DSTextArea(
        .textAreaNotes,
        text: text(.notes),
        prompt: .textAreaPlaceholder,
        message: .textAreaMaxLength(count: maxLength),
        maxLength: maxLength,
        showsCharacterCount: true,
        characterCount: { .textAreaCharacterCount(count: $0, maxLength: $1) }
      )
    }

    ShowcaseGroup(title: .textAreaGroupDefaultCounter) {
      DSTextArea(
        .textAreaNotes,
        text: text(.defaultCounter),
        prompt: .textAreaPlaceholder,
        maxLength: maxLength,
        showsCharacterCount: true
      )
    }

    ShowcaseGroup(title: .textAreaGroupError) {
      DSTextArea(
        .textAreaComment,
        text: text(.error),
        message: .textAreaRequired,
        state: .error,
        errorAnnouncement: .textAreaRequiredAnnouncement
      )
    }

    ShowcaseGroup(title: .textAreaGroupFocused) {
      DSTextArea(.textAreaComment, text: text(.focused), prompt: .textAreaPlaceholder, state: .focused)
    }

    ShowcaseGroup(title: .textAreaGroupDisabled) {
      DSTextArea(.textAreaComment, text: text(.disabled), prompt: .textAreaPlaceholder)
        .disabled(true)
    }
  }

  @ViewBuilder
  private var styles: some View {
    ShowcaseGroup(title: .textAreaGroupCornerStyle) {
      DSTextArea(.textAreaCornerCapsule, text: text(.capsule), minHeight: .controlSizeXL, cornerStyle: .capsule)
      DSTextArea(.textAreaCornerFixed, text: text(.fixed), cornerStyle: .fixed(.cornerRadiusXS))
      DSTextArea(.textAreaCornerConcentric, text: text(.concentric), cornerStyle: .concentric())
        .showcaseConcentricContainer()
    }

    ShowcaseGroup(title: .textAreaGroupAppearance) {
      DSTextArea(
        .textAreaTintedAppearance,
        text: text(.appearance),
        prompt: .textAreaPlaceholder,
        state: .focused,
        appearance: .tinted(.dsSecondaryAccent)
      )
    }

    ShowcaseGroup(title: .textAreaGroupCustomAppearance) {
      DSTextArea(
        .textAreaCustomAppearance,
        text: text(.custom),
        prompt: .textAreaPlaceholder,
        message: .textAreaHelperText,
        appearance: .showcaseCustom
      )
    }
  }
  #endif

  private func text(_ sample: TextAreaSample) -> Binding<String> {
    $texts[text: sample]
  }
}

private enum TextAreaSample: Hashable {
  case notes
  case defaultCounter
  case error
  case focused
  case disabled
  case capsule
  case fixed
  case concentric
  case appearance
  case custom
}
