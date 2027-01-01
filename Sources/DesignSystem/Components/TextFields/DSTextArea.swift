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
  @State private var correctedSelection: TextSelection?
  @State private var rejectedEdits = 0
  @State private var typing = DSTyping()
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
        text: typedText,
        selection: selection,
        prompt: promptText,
        axis: .vertical
      ) {
        Text(name)
      }
      .labelsHidden()
      .accessibilityLabel(Text(name), isEnabled: !name.key.isEmpty)
      .lineLimit(minLines...)
      .submitLabel(.return)
      .modifier(
        DSNativeTextFieldStyle(
          variant: .bordered,
          cornerStyle: cornerStyle,
          appearance: appearance,
          state: resolvedState
        )
      )
      .modifier(DSErrorHint(errorAnnouncement: errorAnnouncement, message: message, state: resolvedState))
      .onChange(of: text) { oldValue, newValue in
        let isTyped = typing.hasChanged
        typing.hasChanged = false
        let edit = DSLimitedEdit(
          newValue,
          replacing: isTyped ? oldValue : "",
          selection: isTyped ? typing.selection : nil,
          maxLength: maxLength
        )
        if edit.text != newValue, let maxLength {
          text = edit.text
          correctedSelection = TextSelection(insertionPoint: edit.insertionPoint)
          guard isTyped else { return }
          rejectedEdits += 1
          Self.countAnnouncement(edit.text.count, maxLength: maxLength, format: characterCount, in: locale)
            .announce(priority: .high)
        }
      }
      .sensoryFeedback(.warning, trigger: rejectedEdits)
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
            .foregroundStyle(appearance.messageColor(state: resolvedState, isEnabled: isEnabled))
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

  private var typedText: Binding<String> {
    Binding {
      text
    } set: { newValue in
      if newValue != text {
        typing.hasChanged = true
      }
      text = newValue
    }
  }

  private var selection: Binding<TextSelection?> {
    Binding {
      correctedSelection
    } set: { newValue in
      if let newValue {
        typing.selection = newValue
      }
      if correctedSelection != nil {
        correctedSelection = nil
      }
    }
  }

  private var promptText: Text {
    guard let color = appearance.promptColor(isEnabled: isEnabled, in: theme.colors) else { return Text(prompt) }
    return Text(prompt).foregroundStyle(color)
  }

  private func counter(maxLength: Int) -> Text {
    if let characterCount {
      return Text(characterCount(text.count, maxLength))
    }
    return Text(verbatim: Self.numbers(count: text.count, maxLength: maxLength, in: locale))
  }

  static func countAnnouncement(
    _ count: Int,
    maxLength: Int,
    format: ((_ count: Int, _ maxLength: Int) -> LocalizedStringResource)?,
    in locale: Locale
  ) -> AttributedString {
    format?(count, maxLength).announcement(after: nil, in: locale)
      ?? AttributedString(numbers(count: count, maxLength: maxLength, in: locale))
  }

  private static func numbers(count: Int, maxLength: Int, in locale: Locale) -> String {
    let number = IntegerFormatStyle<Int>.number.locale(locale)
    return "\(count.formatted(number))/\(maxLength.formatted(number))"
  }
}

@MainActor
private final class DSTyping {
  var hasChanged = false
  var selection: TextSelection?
}

struct DSLimitedEdit {
  let text: String
  let insertionPoint: String.Index

  init(_ text: String, replacing previous: String, selection: TextSelection? = nil, maxLength: Int?) {
    guard let maxLength, text.count > maxLength else {
      self.text = text
      insertionPoint = text.endIndex
      return
    }
    var start = zip(text, previous).prefix { $0 == $1 }.count
    var end = zip(text.dropFirst(start).reversed(), previous.dropFirst(start).reversed()).prefix { $0 == $1 }.count
    if
      let length = Self.lengthAfterCursor(selection, in: text), length > end, length - end <= start,
      text.suffix(length) == previous.suffix(length) {
      start -= length - end
      end = length
    }
    let room = max(0, maxLength - start - end)
    let added = text.dropFirst(start).dropLast(end).prefix(room)
    self.text = String(text.prefix(start)) + added + text.suffix(end)
    insertionPoint = self.text.index(self.text.startIndex, offsetBy: start + added.count)
  }

  private static func lengthAfterCursor(_ selection: TextSelection?, in text: String) -> Int? {
    guard case let .selection(range) = selection?.indices else { return nil }
    return (Array(text.indices) + [text.endIndex]).firstIndex(of: range.upperBound).map { text.count - $0 }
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
