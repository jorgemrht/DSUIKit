import DSUIKit
import SwiftUI

struct TextAreaShowcase: View {
  private let maxLength = 120
  @State private var texts: [TextAreaSample: String] = [:]

  var body: some View {
    ShowcasePage {
      #if os(tvOS) || os(watchOS)
      ContentUnavailableView {
        Label {
          Text(.textAreaUnavailable)
        } icon: {
          Image(systemSymbol: .unavailable)
        }
      }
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

    ShowcaseGroup(title: .textAreaGroupDisabled) {
      DSTextArea(.textAreaComment, text: text(.disabled), prompt: .textAreaPlaceholder)
        .disabled(true)
    }
  }

  @ViewBuilder
  private var styles: some View {
    #if os(macOS)
    ShowcaseGroup(title: .textAreaGroupCornerStyle) {
      DSTextArea(.textAreaCornerCapsule, text: text(.capsule), minLines: 2, cornerStyle: .capsule)
      DSTextArea(.textAreaCornerRounded, text: text(.rounded), minLines: 2, cornerStyle: .fixed(.cornerRadiusM))
    }
    #endif

    ShowcaseGroup(title: .textAreaGroupAppearance) {
      DSTextArea(
        .textAreaTintedAppearance,
        text: text(.appearance),
        prompt: .textAreaPlaceholder,
        appearance: .tinted(.dsSuccess)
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
  case disabled
  case capsule
  case rounded
  case appearance
  case custom
}
