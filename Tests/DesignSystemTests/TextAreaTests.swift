#if !os(tvOS) && !os(watchOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct TextAreaTests {
  private let appearance = DSTextFieldAppearance.default

  @Test func `the prompt keeps apple's color until the theme sets one`() {
    let themed = DSColorTheme(labelTertiary: .green, placeholder: .purple)
    #expect(appearance.promptColor(isEnabled: true, in: .default) == nil)
    #expect(appearance.promptColor(isEnabled: false, in: .default) == nil)
    #expect(appearance.promptColor(isEnabled: true, in: themed).map(described) == "dsPlaceholder")
    #expect(appearance.promptColor(isEnabled: false, in: themed).map(described) == "dsLabel.tertiary")
  }

  @Test func `the prompt keeps the color of an appearance`() {
    let custom = DSTextFieldAppearance(placeholder: .dsLabel.secondary, disabledContent: .dsLabel.quaternary)
    #expect(custom.promptColor(isEnabled: true, in: .default).map(described) == "dsLabel.secondary")
    #expect(custom.promptColor(isEnabled: false, in: .default).map(described) == "dsLabel.quaternary")
  }

  @Test(arguments: ["", "Typed"])
  func `the title names the area, and the prompt when there is no title`(text: String) {
    #expect(DSTextArea("Notes", text: .constant(text)).name == "Notes")
    #expect(DSTextArea("Notes", text: .constant(text), prompt: "Write").name == "Notes")
    #expect(DSTextArea(text: .constant(text), prompt: "Write").name == "Write")
  }
}
#endif
