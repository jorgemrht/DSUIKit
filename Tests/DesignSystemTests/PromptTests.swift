#if !os(watchOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct PromptTests {
  @Test(arguments: [(button: "Continue", expected: ["main"]), (button: "Not now", expected: ["second"])])
  func `each button of a prompt runs its own action`(button: String, expected: [String]) async throws {
    let log = ActionLog()
    let window = try await show(prompt(
      action: { log.actions.append("main") },
      secondaryButtonTitle: "Not now",
      secondaryAction: { log.actions.append("second") }
    ))

    #expect(window.press(button))
    #expect(log.actions == expected)
  }

  @Test func `a prompt shows the main button before the second one`() async throws {
    let window = try await show(prompt(secondaryButtonTitle: "Not now", secondaryAction: {}))

    #expect(window.buttons == ["Continue", "Not now"])
  }

  @Test func `a prompt without a second action has one button`() async throws {
    let window = try await show(prompt())

    #expect(window.buttons == ["Continue"])
  }

  @Test func `a second title without its action shows no button that does nothing`() async throws {
    let window = try await show(prompt(secondaryButtonTitle: "Not now"))

    #expect(window.buttons == ["Continue"])
  }

  #if os(macOS)
  @Test func `on the mac the main button of a prompt is extra large and as wide as the column`() async throws {
    let window = try await show(prompt())
    let apple = try await show(Button("Continue") {}.buttonStyle(.borderedProminent).controlSize(.extraLarge))
    let button = try #require(window.firstButtonFrame)

    #expect(button.width == 400)
    #expect(try button.height == #require(apple.firstButtonFrame).height)
  }
  #endif

  private func prompt(
    action: @escaping @MainActor () -> Void = {},
    secondaryButtonTitle: LocalizedStringResource? = nil,
    secondaryAction: (@MainActor () -> Void)? = nil
  ) -> some View {
    DSPromptView(
      systemSymbol: DSSystemSymbol("star"),
      title: "Backup",
      subtitle: "Keep a copy of your data.",
      buttonTitle: "Continue",
      action: action,
      secondaryButtonTitle: secondaryButtonTitle,
      secondaryAction: secondaryAction
    )
  }

  private func show(_ content: some View) async throws -> HostWindow {
    let window = HostWindow(
      content.environment(\.accessibilityEnabled, true),
      size: CGSize(width: 1000, height: 900)
    )
    try await window.settle()
    try await window.settle()
    return window
  }
}

@MainActor
final class ActionLog {
  var actions: [String] = []
}
#endif
