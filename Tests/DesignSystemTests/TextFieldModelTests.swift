@testable import dsUIkit
import SwiftUI
import Synchronization
import Testing

struct ContextCase: CustomTestStringConvertible {
  let state: DSTextFieldState
  let isFocused: Bool
  let context: DSFieldContext?
  let expected: DSTextFieldState

  var testDescription: String {
    "\(state) focused=\(isFocused) context=\(context == nil ? "none" : "set") → \(expected)"
  }
}

struct TextFieldModelTests {
  private let defaultAppearance = DSTextFieldAppearance.default

  @Test func `states and variants list every case`() {
    #expect(DSTextFieldState.allCases == [.normal, .focused, .error])
    #expect(DSTextFieldVariant.allCases == [.plain, .tinted, .bordered, .underlined])
  }

  @Test(arguments: [
    (DSTextFieldState.normal, true, "dsLabel.secondary", "dsLabel.secondary"),
    (.focused, true, "dsLabel.secondary", "dsLabel.secondary"),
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
    (true, "dsLabel", "dsLabel.secondary", "dsPlaceholder", "dsFill.tertiary"),
    (false, "dsLabel.tertiary", "dsLabel.tertiary", "dsLabel.tertiary", "dsFill.quaternary")
  ])
  func `content prompt placeholder and container colors depend on enabled`(
    isEnabled: Bool,
    content: String,
    prompt: String,
    placeholder: String,
    container: String
  ) {
    #expect(described(defaultAppearance.contentColor(isEnabled: isEnabled)) == content)
    #expect(described(defaultAppearance.accessoryColor(isEnabled: isEnabled)) == prompt)
    #expect(described(defaultAppearance.placeholderColor(isEnabled: isEnabled)) == placeholder)
    #expect(described(defaultAppearance.containerColor(isEnabled: isEnabled)) == container)
  }

  @Test(arguments: DSTextFieldVariant.allCases)
  func `outline follows the state while enabled`(variant: DSTextFieldVariant) {
    #expect(described(defaultAppearance.outlineColor(state: .normal, isEnabled: true, variant: variant)) ==
      "dsSeparator.opaque")
    #expect(described(defaultAppearance.outlineColor(state: .focused, isEnabled: true, variant: variant)) == "dsAccent")
    #expect(described(defaultAppearance.outlineColor(state: .error, isEnabled: true, variant: variant)) == "dsError")
  }

  @Test(arguments: [
    (DSTextFieldVariant.plain, "none"),
    (.tinted, "dsSeparator"),
    (.underlined, "dsSeparator"),
    (.bordered, "dsSeparator")
  ])
  func `disabled outline depends on the variant`(variant: DSTextFieldVariant, expected: String) {
    #expect(described(defaultAppearance.outlineColor(state: .normal, isEnabled: false, variant: variant)) == expected)
  }

  @Test func `the bordered container is the grouped secondary background`() {
    #expect(described(defaultAppearance.borderedContainer) == "dsGroupedBackground.secondary")
  }

  @Test func `custom appearance replaces the default colors`() throws {
    let custom = DSTextFieldAppearance(
      text: .red,
      accessory: .green,
      placeholder: .gray,
      label: .blue,
      helper: .orange,
      container: .yellow,
      indicator: .purple,
      focusedIndicator: .pink,
      error: .brown,
      disabledTintedIndicator: .mint,
      disabledBorderedIndicator: .teal
    )
    #expect(try rgba(custom.contentColor(isEnabled: true)) == rgba(.red))
    #expect(try rgba(custom.placeholderColor(isEnabled: true)) == rgba(.gray))
    #expect(try rgba(custom.labelColor(state: .normal, isEnabled: true)) == rgba(.blue))
    #expect(try rgba(custom.supportColor(state: .normal, isEnabled: true)) == rgba(.orange))
    #expect(try rgba(custom.outlineColor(state: .focused, isEnabled: true, variant: .bordered)) == rgba(.pink))
    #expect(try rgba(custom.outlineColor(state: .normal, isEnabled: false, variant: .tinted)) == rgba(.mint))
    #expect(try rgba(custom.outlineColor(state: .normal, isEnabled: false, variant: .bordered)) == rgba(.teal))
    #expect(described(custom.borderedContainer) == "dsGroupedBackground.secondary")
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
    ContextCase(state: .normal, isFocused: false, context: nil, expected: .normal),
    ContextCase(state: .normal, isFocused: true, context: nil, expected: .focused),
    ContextCase(
      state: .normal,
      isFocused: false,
      context: DSFieldContext(result: .invalid("Wrong"), focus: .external(isFocused: false)),
      expected: .error
    ),
    ContextCase(
      state: .normal,
      isFocused: false,
      context: DSFieldContext(result: .valid, focus: .external(isFocused: true)),
      expected: .focused
    ),
    ContextCase(
      state: .normal,
      isFocused: true,
      context: DSFieldContext(result: .valid, focus: .external(isFocused: false)),
      expected: .normal
    ),
    ContextCase(
      state: .error,
      isFocused: false,
      context: DSFieldContext(result: .valid, focus: .external(isFocused: false)),
      expected: .error
    ),
    ContextCase(
      state: .normal,
      isFocused: true,
      context: DSFieldContext(result: .invalid("Wrong"), focus: .local),
      expected: .error
    ),
    ContextCase(
      state: .normal,
      isFocused: true,
      context: DSFieldContext(result: .valid, focus: .local),
      expected: .focused
    )
  ])
  func `the field context decides the state of a text field`(scenario: ContextCase) {
    #expect(scenario.state.resolved(isFocused: scenario.isFocused, in: scenario.context) == scenario.expected)
  }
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
