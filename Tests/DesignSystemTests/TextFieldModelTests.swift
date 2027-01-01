@testable import DSUIKit
import SwiftUI
import Synchronization
import Testing

struct ContextCase: Sendable {
  let state: DSTextFieldState
  let result: DSValidationResult?
  let expected: DSTextFieldState
}

@MainActor
struct TextFieldModelTests {
  private let defaultAppearance = DSTextFieldAppearance.default

  #if os(tvOS) || os(watchOS)
  nonisolated private static let showsClearButtonOutOfEditing = true
  #else
  nonisolated private static let showsClearButtonOutOfEditing = false
  #endif

  nonisolated private static var errorText: String {
    #if os(visionOS)
    "dsLabel"
    #else
    "dsError"
    #endif
  }

  @Test func `states and variants list every case`() {
    #expect(DSTextFieldState.allCases == [.normal, .error])
    #expect(DSTextFieldVariant.allCases == [.automatic, .plain, .bordered])
  }

  @Test(arguments: [
    (DSTextFieldState.normal, true, "dsLabel.secondary", "dsLabel.secondary"),
    (.error, true, errorText, errorText),
    (.normal, false, "dsLabel.tertiary", "dsLabel.tertiary"),
    (.error, false, "dsLabel.tertiary", "dsLabel.tertiary")
  ])
  func `label and support colors switch to error and turn tertiary when disabled`(
    state: DSTextFieldState,
    isEnabled: Bool,
    label: String,
    support: String
  ) {
    #expect(described(defaultAppearance.titleColor(state: state, isEnabled: isEnabled)) == label)
    #expect(described(defaultAppearance.messageColor(state: state, isEnabled: isEnabled)) == support)
  }

  nonisolated private static var disabledContent: String? {
    #if os(macOS)
    nil
    #else
    "dsLabel.tertiary"
    #endif
  }

  @Test(arguments: [
    (true, "dsLabel" as String?, "dsLabel.secondary", "dsPlaceholder"),
    (false, disabledContent, "dsLabel.tertiary", "dsLabel.tertiary")
  ])
  func `content accessory and placeholder colors depend on enabled`(
    isEnabled: Bool,
    content: String?,
    accessory: String,
    placeholder: String
  ) {
    #expect(defaultAppearance.contentColor(isEnabled: isEnabled, in: .default).map(described) == content)
    #expect(described(defaultAppearance.accessoryColor(isEnabled: isEnabled)) == accessory)
    #expect(described(defaultAppearance.placeholderColor(isEnabled: isEnabled)) == placeholder)
  }

  @Test func `an unavailable field keeps the color of the theme and of an appearance`() {
    let themed = DSColorTheme(labelTertiary: .green)
    let custom = DSTextFieldAppearance(disabledContent: .dsLabel.quaternary)
    #expect(defaultAppearance.contentColor(isEnabled: false, in: themed).map(described) == "dsLabel.tertiary")
    #expect(custom.contentColor(isEnabled: false, in: .default).map(described) == "dsLabel.quaternary")
  }

  @Test(arguments: [
    (DSTextFieldState.normal, "dsAccent"),
    (.error, "dsError")
  ])
  func `the field is tinted with the accent and with the error color on error`(state: DSTextFieldState, tint: String) {
    #expect(described(defaultAppearance.tintColor(state: state)) == tint)
  }

  @Test(arguments: [
    (DSCornerStyle.capsule, TextInputBorderShape.capsule),
    (.fixed(.cornerRadiusS), .roundedRectangle),
    (.concentric(), .roundedRectangle)
  ])
  func `a corner style picks Apple's text input border shape`(style: DSCornerStyle, shape: TextInputBorderShape) {
    #expect(style.textInputBorderShape == shape)
  }

  @Test func `custom appearance replaces the default colors`() throws {
    let custom = DSTextFieldAppearance(
      text: .red,
      accessory: .green,
      placeholder: .gray,
      title: .blue,
      message: .orange,
      error: .brown,
      tint: .pink
    )
    #expect(try rgba(#require(custom.contentColor(isEnabled: true, in: .default))) == rgba(.red))
    #expect(try rgba(custom.accessoryColor(isEnabled: true)) == rgba(.green))
    #expect(try rgba(custom.placeholderColor(isEnabled: true)) == rgba(.gray))
    #expect(try rgba(custom.titleColor(state: .normal, isEnabled: true)) == rgba(.blue))
    #expect(try rgba(custom.messageColor(state: .normal, isEnabled: true)) == rgba(.orange))
    #expect(try rgba(custom.tintColor(state: .normal)) == rgba(.pink))
    #expect(try rgba(custom.tintColor(state: .error)) == rgba(.brown))
  }

  @Test func `clear accessory is visible only with text and empties the binding`() throws {
    let box = Mutex("")
    let binding = Binding(get: { box.withLock { $0 } }, set: { newValue in box.withLock { $0 = newValue } })

    let empty = try #require(DSTextFieldAccessory.clear(binding, title: "Clear", systemSymbol: .testClose).clearButton)
    #expect(!empty.isVisible)

    box.withLock { $0 = "text" }
    let filled = try #require(DSTextFieldAccessory.clear(binding, title: "Clear", systemSymbol: .testClose).clearButton)
    #expect(filled.isVisible)
    #expect(filled.whileEditing)
    #expect(filled.systemSymbol == .testClose)
    filled.action()
    #expect(box.withLock { $0.isEmpty })
  }

  @Test(arguments: [
    (true, true, true, true),
    (true, true, false, showsClearButtonOutOfEditing),
    (true, false, false, true),
    (true, false, true, true),
    (false, true, true, false),
    (false, false, false, false)
  ])
  func `the clear button shows only while editing unless asked otherwise, or always on the watch and apple tv`(
    isVisible: Bool,
    whileEditing: Bool,
    isFocused: Bool,
    expected: Bool
  ) {
    #expect(
      DSTextFieldAccessory.showsClearButton(isVisible: isVisible, whileEditing: whileEditing, isFocused: isFocused)
        == expected
    )
  }

  nonisolated private static let showsSymbolBesideButton = {
    #if os(watchOS)
    false
    #else
    true
    #endif
  }()

  @Test(arguments: [
    (AccessoryKind.none, true),
    (.systemSymbol, true),
    (.text, true),
    (.button, showsSymbolBesideButton),
    (.clearButton, showsSymbolBesideButton)
  ])
  func `a field gives up its symbol for a button only on the watch`(kind: AccessoryKind, showsSymbol: Bool) throws {
    let log = FrameLog()
    let field = Color.clear.frame(height: 44).logsFrame("field", in: log)
      .dsTextField(systemSymbol: .testStar, accessory: kind.accessory)
      .logsFrame("row", in: log)
    _ = try #require(ImageRenderer(content: field.frame(width: 300)).cgImage)

    #expect(try (#require(log.frames["field"]).minX > #require(log.frames["row"]).minX) == showsSymbol)
  }

  #if os(tvOS)
  @Test func `a field leaves room to its button when it grows with the focus`() throws {
    let log = FrameLog()
    let field = Color.clear.frame(height: 66).logsFrame("field", in: log)
      .dsTextField(accessory: .button(title: "Search", systemSymbol: .testClose) {})
      .logsFrame("row", in: log)
    _ = try #require(ImageRenderer(content: field.frame(width: 500)).cgImage)
    let row = try #require(log.frames["row"])

    #expect(try row.maxX - #require(log.frames["field"]).maxX == .controlSizeS + .spacingS)
  }
  #endif

  #if !os(tvOS) && !os(watchOS)
  @Test(arguments: [
    LimitCase(text: "abcdef", maxLength: 3, expected: "abc"),
    LimitCase(text: "abc", maxLength: 3, expected: "abc"),
    LimitCase(text: "ab", maxLength: 3, expected: "ab"),
    LimitCase(text: "abcdef", maxLength: nil, expected: "abcdef"),
    LimitCase(text: "", maxLength: 0, expected: ""),
    LimitCase(text: "👍🏽👍🏽👍🏽", maxLength: 2, expected: "👍🏽👍🏽")
  ])
  func `text area limits the text to the maximum length`(scenario: LimitCase) {
    #expect(DSLimitedEdit(scenario.text, replacing: "", maxLength: scenario.maxLength).text == scenario.expected)
  }

  @Test(arguments: [
    EditCase(previous: "ABCDE", text: "ZABCDE", expected: "ABCDE"),
    EditCase(previous: "ABCDE", text: "ABZCDE", expected: "ABCDE"),
    EditCase(previous: "ABCDE", text: "ABCDEZ", expected: "ABCDE"),
    EditCase(previous: "AAAAA", text: "AAAAAA", expected: "AAAAA"),
    EditCase(previous: "ABC", text: "AwxyzBC", expected: "AwxBC"),
    EditCase(previous: "ABCDE", text: "AwxyzE", expected: "AwxyE"),
    EditCase(previous: "ABCDEFGH", text: "ABCDEFG", expected: "ABCDEFG"),
    EditCase(previous: "ABCDEFGH", text: "ABCDEFGHZ", expected: "ABCDEFGH"),
    EditCase(previous: "👍🏽👍🏽👍🏽👍🏽👍🏽", text: "👍🏽👍👍🏽👍🏽👍🏽👍🏽", expected: "👍🏽👍🏽👍🏽👍🏽👍🏽"),
    EditCase(previous: "cafe\u{301}s", text: "cafe\u{301}zs", expected: "cafe\u{301}s"),
    EditCase(previous: "hello", text: "goodbye", expected: "goodb")
  ])
  func `text that does not fit is left out and what was written stays`(scenario: EditCase) {
    #expect(DSLimitedEdit(scenario.text, replacing: scenario.previous, maxLength: 5).text == scenario.expected)
  }

  @Test(arguments: [
    CursorCase(previous: "AAAAA", text: "AAAAAA", cursor: 1, expected: 0),
    CursorCase(previous: "hello", text: "helllo", cursor: 4, expected: 3),
    CursorCase(previous: "ABCDE", text: "ABZCDE", cursor: 3, expected: 2),
    CursorCase(previous: "ABCDE", text: "ZABCDE", cursor: 6, expected: 0)
  ])
  func `the cursor stays where the letter that does not fit was typed`(scenario: CursorCase) {
    let cursor = scenario.text.index(scenario.text.startIndex, offsetBy: scenario.cursor)
    let edit = DSLimitedEdit(
      scenario.text,
      replacing: scenario.previous,
      selection: TextSelection(insertionPoint: cursor),
      maxLength: 5
    )

    #expect(edit.text == scenario.previous)
    #expect(edit.text.distance(from: edit.text.startIndex, to: edit.insertionPoint) == scenario.expected)
  }

  @Test(arguments: [
    CountCase(locale: "en_US", format: nil, expected: "1,500/1,500"),
    CountCase(locale: "de_DE", format: nil, expected: "1.500/1.500"),
    CountCase(locale: "en_US", format: { "\($0) of \($1)" }, expected: "1,500 of 1,500")
  ])
  func `a full text area announces its count as the counter shows it`(scenario: CountCase) {
    let announcement = DSTextArea.countAnnouncement(
      1500,
      maxLength: 1500,
      format: scenario.format,
      in: Locale(identifier: scenario.locale)
    )

    #expect(String(announcement.characters) == scenario.expected)
  }
  #endif

  @Test(arguments: [
    ContextCase(state: .normal, result: nil, expected: .normal),
    ContextCase(state: .normal, result: .valid, expected: .normal),
    ContextCase(state: .normal, result: .invalid("Wrong"), expected: .error),
    ContextCase(state: .error, result: .valid, expected: .error)
  ])
  func `the field context decides the state of a text field`(scenario: ContextCase) {
    let context = DSFieldContext(result: scenario.result, focus: .local)

    #expect(scenario.state.resolved(in: context) == scenario.expected)
  }

  @Test(arguments: [
    HintCase(announcement: "Fix it", message: nil, state: .error, hint: "Fix it"),
    HintCase(announcement: "Fix it", message: "Wrong", state: .error, hint: nil),
    HintCase(announcement: "Fix it", message: nil, state: .normal, hint: nil),
    HintCase(announcement: nil, message: nil, state: .error, hint: nil)
  ])
  func `an error without a message is read as the field's hint`(scenario: HintCase) {
    let hint = DSErrorHint.hint(
      errorAnnouncement: scenario.announcement,
      message: scenario.message,
      state: scenario.state
    )

    #expect(hint == scenario.hint)
  }
}

enum AccessoryKind {
  case none
  case systemSymbol
  case text
  case button
  case clearButton

  var accessory: DSTextFieldAccessory? {
    switch self {
    case .none: nil
    case .systemSymbol: .systemSymbol(.testStar)
    case .text: .text("Suffix")
    case .button: .button(title: "Search", systemSymbol: .testSearch) {}
    case .clearButton: .clearButton(title: "Clear", systemSymbol: .testClose, isVisible: false) {}
    }
  }
}

struct HintCase: Sendable {
  let announcement: LocalizedStringResource?
  let message: LocalizedStringResource?
  let state: DSTextFieldState
  let hint: LocalizedStringResource?
}

struct CountCase: Sendable {
  let locale: String
  let format: (@Sendable (_ count: Int, _ maxLength: Int) -> LocalizedStringResource)?
  let expected: String
}

struct CursorCase: Sendable {
  let previous: String
  let text: String
  let cursor: Int
  let expected: Int
}

struct EditCase: Sendable {
  let previous: String
  let text: String
  let expected: String
}

struct LimitCase {
  let text: String
  let maxLength: Int?
  let expected: String
}

struct ClearButtonParts {
  let systemSymbol: DSSystemSymbol
  let isVisible: Bool
  let whileEditing: Bool
  let action: () -> Void
}

private extension DSTextFieldAccessory {
  var clearButton: ClearButtonParts? {
    guard case let .clearButton(_, systemSymbol, isVisible, whileEditing, action) = self else { return nil }
    return ClearButtonParts(
      systemSymbol: systemSymbol,
      isVisible: isVisible,
      whileEditing: whileEditing,
      action: action
    )
  }
}
