@testable import dsUIkit
import SwiftUI
import Testing

struct LabelStyleTests {
  @Test func `a label keeps the icon's own color by default`() {
    #expect(DSLabelStyle.ds.iconTint == nil)
    #expect(DSLabelStyle.ds(iconEdge: .trailing).iconTint == nil)
  }

  @Test func `a label can tint its icon with a role`() {
    let style = DSLabelStyle.ds(iconEdge: .trailing, spacing: .spacingS, iconTint: .dsWarning)
    #expect(style.iconTint != nil)
    #expect(style.iconEdge == .trailing)
    #expect(style.spacing == .spacingS)
  }
}
