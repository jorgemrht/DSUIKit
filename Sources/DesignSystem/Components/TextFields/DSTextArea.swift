import SwiftUI

#if !os(tvOS) && !os(watchOS)

public struct DSTextArea: View {
  private let title: LocalizedStringResource?
  private let prompt: LocalizedStringResource
  private let message: LocalizedStringResource?
  private let state: DSTextFieldState
  private let errorAnnouncement: LocalizedStringResource?
  private let minLines: Int
  private let maxLength: Int?
  private let showsCharacterCount: Bool
  private let characterCount: ((_ count: Int, _ maxLength: Int) -> LocalizedStringResource)?
  private let cornerStyle: DSCornerStyle?
  private let appearance: DSTextFieldAppearance

  @Binding private var text: String
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.locale) private var locale
  @Environment(\.dsFieldContext) private var fieldContext
  @Environment(\.dsTheme) private var theme

  public init(
    _ title: LocalizedStringResource,
    text: Binding<String>,
    prompt: LocalizedStringResource = "",
    message: LocalizedStringResource? = nil,
    state: DSTextFieldState = .normal,
    errorAnnouncement: LocalizedStringResource? = nil,
    minLines: Int = 5,
    maxLength: Int? = nil,
    showsCharacterCount: Bool = false,
    characterCount: ((_ count: Int, _ maxLength: Int) -> LocalizedStringResource)? = nil,
    cornerStyle: DSCornerStyle? = nil,
    appearance: DSTextFieldAppearance = .default
  ) {
    self.init(
      optionalTitle: title,
      text: text,
      prompt: prompt,
      message: message,
      state: state,
      errorAnnouncement: errorAnnouncement,
      minLines: minLines,
      maxLength: maxLength,
      showsCharacterCount: showsCharacterCount,
      characterCount: characterCount,
      cornerStyle: cornerStyle,
      appearance: appearance
    )
  }

  public init(
    text: Binding<String>,
    prompt: LocalizedStringResource,
    message: LocalizedStringResource? = nil,
    state: DSTextFieldState = .normal,
    errorAnnouncement: LocalizedStringResource? = nil,
    minLines: Int = 5,
    maxLength: Int? = nil,
    showsCharacterCount: Bool = false,
    characterCount: ((_ count: Int, _ maxLength: Int) -> LocalizedStringResource)? = nil,
    cornerStyle: DSCornerStyle? = nil,
    appearance: DSTextFieldAppearance = .default
  ) {
    self.init(
      optionalTitle: nil,
      text: text,
      prompt: prompt,
      message: message,
      state: state,
      errorAnnouncement: errorAnnouncement,
      minLines: minLines,
      maxLength: maxLength,
      showsCharacterCount: showsCharacterCount,
      characterCount: characterCount,
      cornerStyle: cornerStyle,
      appearance: appearance
    )
  }

  private init(
    optionalTitle title: LocalizedStringResource?,
    text: Binding<String>,
    prompt: LocalizedStringResource,
    message: LocalizedStringResource?,
    state: DSTextFieldState,
    errorAnnouncement: LocalizedStringResource?,
    minLines: Int,
    maxLength: Int?,
    showsCharacterCount: Bool,
    characterCount: ((_ count: Int, _ maxLength: Int) -> LocalizedStringResource)?,
    cornerStyle: DSCornerStyle?,
    appearance: DSTextFieldAppearance
  ) {
    self.title = title
    _text = text
    self.prompt = prompt
    self.message = message
    self.state = state
    self.errorAnnouncement = errorAnnouncement
    self.minLines = minLines
    self.maxLength = maxLength
    self.showsCharacterCount = showsCharacterCount
    self.characterCount = characterCount
    self.cornerStyle = cornerStyle
    self.appearance = appearance
  }

  public var body: some View {
    let resolvedState = state.resolved(in: fieldContext)
    let message = fieldContext.validationMessage ?? message

    DSFieldLayout(title: title, state: resolvedState, appearance: appearance, hasMessage: message != nil) {
      TextField(
        text: $text,
        prompt: promptText,
        axis: .vertical
      ) {
        Text(name)
      }
      .labelsHidden()
      .accessibilityLabel(Text(name), isEnabled: !name.key.isEmpty)
      .lineLimit(minLines...)
      .modifier(
        DSNativeTextFieldStyle(
          variant: .bordered,
          cornerStyle: cornerStyle,
          appearance: appearance,
          state: resolvedState
        )
      )
      .modifier(DSErrorHint(errorAnnouncement: errorAnnouncement, message: message, state: resolvedState))
      .onChange(of: text) { _, newValue in
        let limited = Self.limited(newValue, to: maxLength)
        if limited != newValue {
          text = limited
        }
      }
    } support: {
      HStack(alignment: .firstTextBaseline, spacing: .spacingXXS) {
        TextFieldSupportText(
          message: message,
          errorAnnouncement: errorAnnouncement,
          state: resolvedState,
          appearance: appearance
        )

        Spacer(minLength: .spacingXXS)

        if showsCharacterCount, let maxLength {
          counter(maxLength: maxLength)
            .foregroundStyle(appearance.supportColor(state: resolvedState, isEnabled: isEnabled))
            .modifier(DSErrorSymbol(
              isShown: resolvedState == .error && message == nil && title == nil,
              color: appearance.error
            ))
            .font(.caption)
        }
      }
    }
  }

  var name: LocalizedStringResource {
    title ?? prompt
  }

  private var promptText: Text {
    guard let color = appearance.promptColor(isEnabled: isEnabled, in: theme.colors) else { return Text(prompt) }
    return Text(prompt).foregroundStyle(color)
  }

  private func counter(maxLength: Int) -> Text {
    if let characterCount {
      return Text(characterCount(text.count, maxLength))
    }
    let number = IntegerFormatStyle<Int>.number.locale(locale)
    return Text(verbatim: "\(text.count.formatted(number))/\(maxLength.formatted(number))")
  }

  static func limited(_ text: String, to maxLength: Int?) -> String {
    guard let maxLength, text.count > maxLength else { return text }
    return String(text.prefix(maxLength))
  }
}

#if DEBUG
#Preview("Text area counter") {
  @Previewable @State var text = ""

  DSThemePreview {
    DSTextArea("Notes", text: $text, prompt: "Write here", maxLength: 120, showsCharacterCount: true)
  }
}

#Preview("Text area error") {
  @Previewable @State var text = ""

  DSThemePreview {
    DSTextArea("Error", text: $text, message: "Required field", state: .error)
  }
}
#endif
#endif
