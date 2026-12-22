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

  @Test func `states and variants list every case`() {
    #expect(DSTextFieldState.allCases == [.normal, .error])
    #expect(DSTextFieldVariant.allCases == [.automatic, .plain, .bordered])
  }

  @Test(arguments: [
    (DSTextFieldState.normal, true, "dsLabel.secondary", "dsLabel.secondary"),
    (.error, true, "dsError", "dsError"),
    (.normal, false, "dsLabel.tertiary", "dsLabel.tertiary"),
    (.error, false, "dsLabel.tertiary", "dsLabel.tertiary")
  ])
  func `label and support colors switch to error and turn tertiary when disabled`(
    state: DSTextFieldState,
    isEnabled: Bool,
    label: String,
    support: String
  ) {
    #expect(described(defaultAppearance.labelColor(state: state, isEnabled: isEnabled)) == label)
    #expect(described(defaultAppearance.supportColor(state: state, isEnabled: isEnabled)) == support)
  }

  @Test(arguments: [
    (true, "dsLabel", "dsLabel.secondary", "dsPlaceholder"),
    (false, "dsLabel.tertiary", "dsLabel.tertiary", "dsLabel.tertiary")
  ])
  func `content accessory and placeholder colors depend on enabled`(
    isEnabled: Bool,
    content: String,
    accessory: String,
    placeholder: String
  ) {
    #expect(described(defaultAppearance.contentColor(isEnabled: isEnabled)) == content)
    #expect(described(defaultAppearance.accessoryColor(isEnabled: isEnabled)) == accessory)
    #expect(described(defaultAppearance.placeholderColor(isEnabled: isEnabled)) == placeholder)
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
      label: .blue,
      helper: .orange,
      error: .brown,
      tint: .pink
    )
    #expect(try rgba(custom.contentColor(isEnabled: true)) == rgba(.red))
    #expect(try rgba(custom.accessoryColor(isEnabled: true)) == rgba(.green))
    #expect(try rgba(custom.placeholderColor(isEnabled: true)) == rgba(.gray))
    #expect(try rgba(custom.labelColor(state: .normal, isEnabled: true)) == rgba(.blue))
    #expect(try rgba(custom.supportColor(state: .normal, isEnabled: true)) == rgba(.orange))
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
    (true, true, false, false),
    (true, false, false, true),
    (true, false, true, true),
    (false, true, true, false),
    (false, false, false, false)
  ])
  func `the clear button shows only while editing unless asked otherwise`(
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
    #expect(DSTextArea.limited(scenario.text, to: scenario.maxLength) == scenario.expected)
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

struct HintCase: Sendable {
  let announcement: LocalizedStringResource?
  let message: LocalizedStringResource?
  let state: DSTextFieldState
  let hint: LocalizedStringResource?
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
