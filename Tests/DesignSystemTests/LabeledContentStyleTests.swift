@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct LabeledContentStyleTests {
  @Test func `each style picks its variant`() {
    let symbol = DSSystemSymbol("iphone")

    #expect(DSLabeledContentStyle.dsFigure.variant == .figure(systemSymbol: nil))
    #expect(DSLabeledContentStyle.dsFigure(systemSymbol: symbol).variant == .figure(systemSymbol: symbol))
    #expect(DSLabeledContentStyle.dsCardHeader.variant == .cardHeader)
  }

  #if !os(watchOS)
  @Test func `VoiceOver reads the title of a card header as a heading, and its value as text`() async throws {
    let window = HostWindow(LabeledContent {
      Text(verbatim: "3")
    } label: {
      Label { Text(verbatim: "Devices") } icon: { Image(systemSymbol: .testStar) }
    }
    .labeledContentStyle(.dsCardHeader)
    .environment(\.accessibilityEnabled, true))
    try await window.settle()

    #expect(window.isHeading("Devices"))
    #expect(!window.isHeading("3"))
  }
  #endif

  #if os(watchOS)
  @Test(arguments: [CGFloat(80), 160])
  func `on the watch the value of a card header goes under a title that does not fit beside it`(width: CGFloat) throws {
    let header = try header(width: width, size: .large)

    #expect(header.title.width == 75)
    #expect((header.value.minY >= header.title.maxY) == (width == 80))
  }
  #else
  @Test(arguments: [DynamicTypeSize.accessibility1, .accessibility5])
  func `with an accessibility text size the value goes under a title that does not fit beside it`(
    size: DynamicTypeSize
  ) throws {
    let narrow = try header(width: 80, size: size)
    let wide = try header(width: 160, size: size)

    #expect(narrow.title.width == 75)
    #expect(narrow.value.minY >= narrow.title.maxY)
    #expect(narrow.value.minX == narrow.title.minX)
    #expect(wide.value.midY == wide.title.midY)
  }

  @Test func `with the other text sizes the value stays beside the title`() throws {
    let header = try header(width: 80, size: .xxxLarge)

    #expect(header.value.midY == header.title.midY)
    #expect(header.value.maxX == 80)
  }
  #endif

  private func header(width: CGFloat, size: DynamicTypeSize) throws -> (title: CGRect, value: CGRect) {
    let log = FrameLog()
    let header = LabeledContent {
      Color.clear.frame(width: 10, height: 10).logsFrame("value", in: log)
    } label: {
      Color.clear.frame(minWidth: 5, idealWidth: 75, maxWidth: 75).frame(height: 10).logsFrame("title", in: log)
    }
    .labeledContentStyle(.dsCardHeader)
    .frame(width: width)
    .environment(\.dynamicTypeSize, size)
    _ = try #require(ImageRenderer(content: header).cgImage)
    return try (#require(log.frames["title"]), #require(log.frames["value"]))
  }
}
