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

  @Test(arguments: DSBannerVariant.allCases)
  func `a status label tints its icon and keeps the system's layout`(status: DSBannerVariant) {
    let style = DSLabelStyle.ds(status: status)

    #expect(style.iconTint != nil)
    #expect(style.usesSystemLayout)
  }

  @Test func `a label can tint its icon with a role`() {
    let style = DSLabelStyle.ds(iconEdge: .trailing, spacing: .spacingS, iconTint: .dsWarning)
    #expect(style.iconTint != nil)
    #expect(style.iconEdge == .trailing)
    #expect(style.spacing == .spacingS)
  }
}
