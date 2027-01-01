#if os(macOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct IconButtonSizeTests {
  private static let symbols = ["star", "ellipsis", "xmark", "person.3.fill"]

  @Test(arguments: [
    (size: ControlSize.small, height: 20),
    (.regular, 24),
    (.large, 28),
    (.extraLarge, 36)
  ] as [(size: ControlSize, height: CGFloat)])
  func `on the mac a round button is as tall as Apple's buttons whatever its symbol`(
    size: ControlSize,
    height: CGFloat
  ) async throws {
    for symbol in Self.symbols {
      let button = Button("More", systemSymbol: DSSystemSymbol(symbol)) {}.controlSize(size)

      #expect(try await frame(button.buttonStyle(.dsIcon(hierarchy: .secondary))).height == height, "\(symbol)")
      #expect(try await frame(button.buttonStyle(.dsIcon(hierarchy: .primary))).height == height, "\(symbol)")
      #expect(try await frame(button.buttonStyle(.dsGlassIcon)).height == height, "\(symbol)")
    }
  }

  @Test func `on the mac the close button of a banner keeps Apple's minimum size`() async throws {
    let close = try await frame(DSBanner("No connection", status: .error) {})

    #expect(close.width >= 20)
    #expect(close.height >= 20)
  }

  private func frame(_ content: some View) async throws -> CGRect {
    let window = HostWindow(
      content.environment(\.accessibilityEnabled, true),
      size: CGSize(width: 600, height: 200)
    )
    try await window.settle()
    try await window.settle()
    return try #require(window.firstButtonFrame)
  }
}
#endif
