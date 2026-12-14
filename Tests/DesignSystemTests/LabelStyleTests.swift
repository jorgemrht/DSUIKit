@testable import dsUIkit
import SwiftUI
import Testing

struct LabelStyleTests {
  @Test func `a label keeps the icon's own color and centers it by default`() {
    #expect(DSLabelStyle.ds.iconTint == nil)
    #expect(DSLabelStyle.ds.alignment == .center)
    #expect(DSLabelStyle.ds(iconEdge: .trailing).iconTint == nil)
    #expect(DSLabelStyle.ds(iconTint: .dsWarning).alignment == .center)
  }

  @Test(arguments: [VerticalAlignment.top, .firstTextBaseline, .bottom])
  func `a label can align its icon`(alignment: VerticalAlignment) {
    #expect(DSLabelStyle.ds(alignment: alignment).alignment == alignment)
    #expect(DSLabelStyle.ds(alignment: alignment, iconTint: .dsAccent).alignment == alignment)
  }

  @Test func `a label can tint its icon with a role`() {
    let style = DSLabelStyle.ds(iconEdge: .trailing, spacing: .spacingS, iconTint: .dsWarning)
    #expect(style.iconTint != nil)
    #expect(style.iconEdge == .trailing)
    #expect(style.spacing == .spacingS)
  }
}
