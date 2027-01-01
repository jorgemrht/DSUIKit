#if os(iOS)
@testable import DSUIKit
import SwiftUI
import Testing
import UIKit

@MainActor
struct TextAreaInputTests {
  @Test(arguments: [
    TypingCase(text: "ABCDE", location: 0, typed: "Z", expected: "ABCDE", cursor: 0),
    TypingCase(text: "ABCDE", location: 2, typed: "Z", expected: "ABCDE", cursor: 2),
    TypingCase(text: "ABCDE", location: 5, typed: "Z", expected: "ABCDE", cursor: 5),
    TypingCase(text: "ABC", location: 1, typed: "wxyz", expected: "AwxBC", cursor: 3),
    TypingCase(text: "ABC", location: 3, typed: "wxyz", expected: "ABCwx", cursor: 5),
    TypingCase(text: "AB", location: 1, typed: "Z", expected: "AZB", cursor: 2),
    TypingCase(text: "AAAAA", location: 0, typed: "A", expected: "AAAAA", cursor: 0),
    TypingCase(text: "hello", location: 3, typed: "l", expected: "hello", cursor: 3),
    TypingCase(text: "A\n\n\nB", location: 1, typed: "\n", expected: "A\n\n\nB", cursor: 1)
  ])
  func `typing in a text area with a limit keeps what was written`(scenario: TypingCase) async throws {
    let model = TextModel(text: scenario.text)
    let window = HostWindow(TextAreaHost(model: model))
    try await window.settle()
    let area = try #require(window.descendant(UITextView.self))

    area.selectedRange = NSRange(location: scenario.location, length: 0)
    area.insertText(scenario.typed)
    try await window.settle()

    #expect(model.text == scenario.expected)
    #expect(area.text == scenario.expected)
    #expect(area.selectedRange.location == scenario.cursor)
  }

  @Test func `the cursor goes to the end of a text that the app sets`() async throws {
    let model = TextModel(text: "")
    let window = HostWindow(TextAreaHost(model: model))
    try await window.settle()
    let area = try #require(window.descendant(UITextView.self))
    area.becomeFirstResponder()
    try await window.settle()
    area.insertText("A")
    try await window.settle()

    model.text = "BCD"
    try await window.settle()
    area.insertText("E")
    try await window.settle()

    #expect(model.text == "BCDE")
  }

  @Test func `a text that the app sets and does not fit keeps its beginning`() async throws {
    let model = TextModel(text: "XYZG")
    let window = HostWindow(TextAreaHost(model: model))
    try await window.settle()

    model.text = "ABCDEFG"
    try await window.settle()

    #expect(model.text == "ABCDE")
  }

  @Test func `a text area keeps a text that arrives without typing`() async throws {
    let model = TextModel(text: "")
    let window = HostWindow(TextAreaHost(model: model))
    try await window.settle()
    let area = try #require(window.descendant(UITextView.self))
    area.becomeFirstResponder()
    try await window.settle()

    area.text = "ABC"
    try await window.settle()
    area.insertText("D")
    try await window.settle()

    #expect(area.text == "ABCD")
    #expect(model.text == "ABCD")
  }

  @Test func `the return key of a text area in a form says that it adds a line`() async throws {
    let window = HostWindow(FormHost())
    try await window.settle()
    let area = try #require(window.descendant(UITextView.self))

    #expect(area.returnKeyType == .default)
  }
}

struct TypingCase: Sendable, CustomTestStringConvertible {
  let text: String
  let location: Int
  let typed: String
  let expected: String
  let cursor: Int

  var testDescription: String {
    "\(typed) at \(location) of \(text)"
  }
}

@MainActor
@Observable
private final class TextModel {
  var text: String

  init(text: String) {
    self.text = text
  }
}

private struct TextAreaHost: View {
  @Bindable var model: TextModel

  var body: some View {
    DSTextArea("Notes", text: $model.text, maxLength: 5, showsCharacterCount: true)
  }
}

private struct FormHost: View {
  private enum Field: CaseIterable {
    case notes
  }

  @State private var notes = ""
  @State private var validation = DSFormValidation<Field>()
  @FocusState private var focus: Field?

  var body: some View {
    DSTextArea("Notes", text: $notes)
      .dsField(Field.notes)
      .dsForm(validation: $validation, focus: $focus)
  }
}

#endif
