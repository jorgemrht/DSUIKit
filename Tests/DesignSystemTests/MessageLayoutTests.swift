#if !os(watchOS) && !os(tvOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct MessageLayoutTests {
  private static let height: CGFloat = 900

  @Test func `the title goes to the top, the content to the middle and the button to the bottom`() throws {
    let log = FrameLog()
    try render(DSMessageView(title: "Title") {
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

  @Test func `the close button goes above the header`() throws {
    let log = FrameLog()
    try render(DSMessageView(title: "Title", onClose: {}) {
      Color.clear.frame(height: 20).logsFrame("header", in: log)
    })
    let header = try #require(log.frames["header"])

    #expect(header.minY > 56)
  }

  @Test func `content that does not fit leaves the button on screen`() throws {
    let log = FrameLog()
    try render(DSMessageView(title: "Title") {} content: {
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
  func `a larger maximum width widens the content and not the button`(maxWidth: CGFloat?, expected: CGFloat) throws {
    let log = FrameLog()
    try render(DSMessageView(title: "Title", maxWidth: maxWidth) {} content: {
      Color.clear.frame(height: 100).logsFrame("content", in: log)
    } actions: {
      Button {} label: { Text(verbatim: "Continue").frame(maxWidth: .infinity) }.logsFrame("button", in: log)
    }, width: 1000)
    let content = try #require(log.frames["content"])
    let button = try #require(log.frames["button"])

    #expect(content.width == expected)
    #expect(button.width == 400)
  }

  private func render(_ screen: some View, width: CGFloat = 400) throws {
    let renderer = ImageRenderer(content: screen.frame(width: width, height: Self.height))
    _ = try #require(renderer.cgImage)
  }
}
#endif
