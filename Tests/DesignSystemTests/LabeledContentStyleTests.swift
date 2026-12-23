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

  #if os(watchOS)
  @Test(arguments: [CGFloat(80), 160])
  func `on the watch the value of a card header goes under a title that does not fit beside it`(width: CGFloat) throws {
    let log = FrameLog()
    let header = LabeledContent {
      Color.clear.frame(width: 10, height: 10).logsFrame("value", in: log)
    } label: {
      Color.clear.frame(minWidth: 5, idealWidth: 75, maxWidth: 75).frame(height: 10).logsFrame("title", in: log)
    }
    .labeledContentStyle(.dsCardHeader)
    .frame(width: width)
    _ = try #require(ImageRenderer(content: header).cgImage)

    let title = try #require(log.frames["title"])
    let value = try #require(log.frames["value"])
    #expect(title.width == 75)
    #expect((value.minY >= title.maxY) == (width == 80))
  }
  #endif
}
