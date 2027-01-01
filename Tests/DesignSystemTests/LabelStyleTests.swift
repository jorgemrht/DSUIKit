@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct LabelStyleTests {
  @Test func `a label keeps the icon's own color and aligns it with the first line by default`() {
    #expect(DSLabelStyle.ds.iconTint == nil)
    #expect(DSLabelStyle.ds.alignment == .firstTextBaseline)
    #expect(DSLabelStyle.ds(iconEdge: .trailing).iconTint == nil)
    #expect(DSLabelStyle.ds(iconTint: .dsWarning).alignment == .firstTextBaseline)
  }

  @Test func `only a leading icon on the first line uses the system's layout`() {
    #expect(DSLabelStyle.ds.usesSystemLayout)
    #expect(DSLabelStyle.ds(iconTint: .dsWarning).usesSystemLayout)
    #expect(!DSLabelStyle.ds(iconEdge: .trailing).usesSystemLayout)
    #expect(!DSLabelStyle.ds(alignment: .center).usesSystemLayout)
    #expect(!DSLabelStyle.ds(alignment: .top).usesSystemLayout)
  }

  @Test(arguments: [VerticalAlignment.top, .center, .bottom])
  func `a label can align its icon`(alignment: VerticalAlignment) {
    #expect(DSLabelStyle.ds(alignment: alignment).alignment == alignment)
    #expect(DSLabelStyle.ds(alignment: alignment, iconTint: .dsAccent).alignment == alignment)
  }

  @Test(arguments: DSStatus.allCases)
  func `a status label tints its icon and keeps the system's layout`(status: DSStatus) {
    let style = DSLabelStyle.ds(status: status)

    #expect(style.iconTint != nil)
    #expect(style.usesSystemLayout)
  }

  @Test(arguments: [HorizontalEdge.leading, .trailing], [VerticalAlignment.firstTextBaseline, .center, .top])
  func `a label gives its icon the width reserved for icons`(
    edge: HorizontalEdge,
    alignment: VerticalAlignment
  ) throws {
    let log = FrameLog()
    let label = Label {
      Color.clear.frame(width: 100, height: 20).logsFrame("title", in: log)
    } icon: {
      Color.clear.frame(width: 20, height: 20).logsFrame("icon", in: log)
    }
    .labelStyle(.ds(iconEdge: edge, spacing: 10, alignment: alignment))
    .labelReservedIconWidth(60)
    _ = try #require(ImageRenderer(content: label).cgImage)
    let title = try #require(log.frames["title"])
    let icon = try #require(log.frames["icon"])

    #expect(abs(title.midX - icon.midX) == 90)
  }

  @Test func `a label can tint its icon with a role`() {
    let style = DSLabelStyle.ds(iconEdge: .trailing, spacing: .spacingS, iconTint: .dsWarning)
    #expect(style.iconTint != nil)
    #expect(style.iconEdge == .trailing)
    #expect(style.spacing == .spacingS)
  }
}
