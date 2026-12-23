#if !os(watchOS) && !os(tvOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct MessageLayoutTests {
  private static let height: CGFloat = 900

  @Test func `the title goes to the top, the content to the middle and the button to the bottom`() async throws {
    let log = FrameLog()
    try await render(DSMessageView(title: "Title") {
      Color.clear.frame(height: 20).logsFrame("header", in: log)
    } content: {
      Color.clear.frame(height: 200).logsFrame("features", in: log)
    } actions: {
      Button {} label: { Text(verbatim: "Continue") }.logsFrame("button", in: log)
    })
    let header = try #require(log.frames["header"])
    let features = try #require(log.frames["features"])
    let button = try #require(log.frames["button"])

    #expect(header.minY == 40)
    #expect(abs(button.maxY - 860) < 1)
    #expect(features.minY - header.maxY > 100)
    #expect(button.minY - features.maxY > 100)
  }

  @Test func `the close button goes above the header`() async throws {
    let log = FrameLog()
    try await render(DSMessageView(title: "Title", onClose: {}) {
      Color.clear.frame(height: 20).logsFrame("header", in: log)
    })
    let header = try #require(log.frames["header"])

    #expect(header.minY > 56)
  }

  @Test func `content that does not fit leaves the button on screen`() async throws {
    let log = FrameLog()
    try await render(DSMessageView(title: "Title") {} content: {
      ForEach(0 ..< 10, id: \.self) { _ in
        Color.clear.frame(height: 120)
      }
    } actions: {
      Button {} label: { Text(verbatim: "Continue") }.logsFrame("button", in: log)
    })
    let button = try #require(log.frames["button"])

    #expect(abs(button.maxY - 860) < 1)
  }

  @Test(arguments: [(maxWidth: CGFloat?.none, expected: CGFloat(400)), (maxWidth: 800, expected: 720)])
  func `a larger maximum width widens the content and not the button`(
    maxWidth: CGFloat?,
    expected: CGFloat
  ) async throws {
    let log = FrameLog()
    try await render(DSMessageView(title: "Title", maxWidth: maxWidth) {} content: {
      Color.clear.frame(height: 100).logsFrame("content", in: log)
    } actions: {
      Button {} label: { Text(verbatim: "Continue").frame(maxWidth: .infinity) }.logsFrame("button", in: log)
    }, width: 1000)
    let content = try #require(log.frames["content"])
    let button = try #require(log.frames["button"])

    #expect(content.width == expected)
    #expect(button.width == 400)
  }

  @Test func `content that grows past the screen keeps its state`() async throws {
    let log = GrowthLog()
    let window = HostWindow(DSMessageView(title: "Title") {} content: {
      GrowingContent(log: log)
    } actions: {
      Button {} label: { Text(verbatim: "Continue") }
    })
    try await window.settle()
    let grow = try #require(log.grow)
    grow()
    try await window.settle()
    try await window.settle()

    #expect(log.height == 900)
    #expect(log.appearances == 1)
  }

  @Test func `a message that filled the screen goes back to the height of its content`() async throws {
    let log = FrameLog()
    let switcher = HeightSwitcher()
    let window = HostWindow(
      SwitchingMessage(switcher: switcher, log: log),
      size: CGSize(width: 400, height: Self.height)
    )
    try await window.settle()
    try await window.settle()
    #expect(log.frames["message"]?.height == 900)

    switcher.usesIdealHeight = true
    try await window.settle()
    try await window.settle()
    let message = try #require(log.frames["message"])

    #expect(message.height > 300)
    #expect(message.height < 600)
  }

  private func render(_ screen: some View, width: CGFloat = 400) async throws {
    let window = HostWindow(screen, size: CGSize(width: width, height: Self.height))
    try await window.settle()
    try await window.settle()
  }
}

@MainActor
@Observable
private final class HeightSwitcher {
  var usesIdealHeight = false
}

private struct SwitchingMessage: View {
  let switcher: HeightSwitcher
  let log: FrameLog

  var body: some View {
    DSMessageView(title: "Title") {} content: {
      Color.clear.frame(height: 200)
    } actions: {
      Button {} label: { Text(verbatim: "Continue") }
    }
    .fixedSize(horizontal: false, vertical: switcher.usesIdealHeight)
    .logsFrame("message", in: log)
  }
}

@MainActor
private final class GrowthLog {
  var height: CGFloat = 0
  var appearances = 0
  var grow: (() -> Void)?
}

private struct GrowingContent: View {
  let log: GrowthLog
  @State private var height: CGFloat = 20

  var body: some View {
    let _ = log.height = height
    Color.clear
      .frame(height: height)
      .onAppear {
        log.appearances += 1
        log.grow = { height = 900 }
      }
  }
}
#endif
