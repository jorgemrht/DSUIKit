#if os(macOS) || os(iOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct AppUpdateScreenTests {
  #if os(iOS)
  @Test(arguments: [1000, 300] as [CGFloat])
  func `the buttons stop growing on a wide screen`(width: CGFloat) {
    let expected = min(480, width - .spacingL * 2)
    for height in [CGFloat(600), 40] {
      let log = FrameLog()
      let layout = DSAppUpdateLayout {
        Color.clear.frame(height: 100)
      } actions: {
        Color.clear.frame(maxWidth: .infinity).frame(height: 40).logsFrame("actions", in: log)
      }
      _ = ImageRenderer(content: layout.frame(width: width, height: height)).cgImage

      #expect(log.frames["actions"]?.width == expected)
      #expect(log.frames["actions"]?.midX == width / 2)
    }
  }
  #endif

  #if os(macOS)
  @Test func `return updates and escape dismisses`() async throws {
    #expect(try await actions(isRequired: false, key: "\r", code: 36) == ["open", "update"])
    #expect(try await actions(isRequired: false, key: "\u{1B}", code: 53) == ["dismiss"])
  }

  @Test func `on the mac the update button is extra large`() async throws {
    let view = try DSAppUpdateView(
      appUpdate: DSAppUpdate(isRequired: true, url: #require(URL(string: "https://apple.com"))),
      texts: DSAppUpdateTexts(title: "T", message: "M", updateButtonTitle: "U", dismissButtonTitle: "D"),
      systemSymbol: .testUpdate,
      onUpdate: {},
      onDismiss: {}
    )
    let update = try await buttonHeight(view)
    let apple = try await buttonHeight(Button("U") {}.buttonStyle(.borderedProminent).controlSize(.extraLarge))

    #expect(update == apple)
  }

  private func buttonHeight(_ content: some View) async throws -> CGFloat {
    let window = HostWindow(
      content.environment(\.accessibilityEnabled, true),
      size: CGSize(width: 600, height: 500)
    )
    try await window.settle()
    try await window.settle()
    return try #require(window.firstButtonFrame).height
  }

  @Test func `escape does not dismiss a required update`() async throws {
    #expect(try await actions(isRequired: true, key: "\r", code: 36) == ["open", "update"])
    #expect(try await actions(isRequired: true, key: "\u{1B}", code: 53).isEmpty)
  }

  private func actions(isRequired: Bool, key: String, code: UInt16) async throws -> [String] {
    var actions: [String] = []
    let view = try DSAppUpdateView(
      appUpdate: DSAppUpdate(isRequired: isRequired, url: #require(URL(string: "https://apple.com"))),
      texts: DSAppUpdateTexts(title: "T", message: "M", updateButtonTitle: "U", dismissButtonTitle: "D"),
      systemSymbol: .testUpdate,
      onUpdate: { actions.append("update") },
      onDismiss: { actions.append("dismiss") }
    )
    .environment(\.openURL, OpenURLAction { _ in
      actions.append("open")
      return .handled
    })
    let window = HostWindow(view)
    try await window.settle()
    let event = try #require(NSEvent.keyEvent(
      with: .keyDown,
      location: .zero,
      modifierFlags: [],
      timestamp: 0,
      windowNumber: window.window.windowNumber,
      context: nil,
      characters: key,
      charactersIgnoringModifiers: key,
      isARepeat: false,
      keyCode: code
    ))
    _ = window.window.performKeyEquivalent(with: event)
    try await window.settle()
    return actions
  }
  #endif
}
#endif
