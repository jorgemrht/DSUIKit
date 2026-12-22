@testable import DSUIKit
import SwiftUI
import Testing

struct LabeledContentStyleTests {
  @Test func `each style picks its variant`() {
    let symbol = DSSystemSymbol("iphone")

    #expect(DSLabeledContentStyle.dsFigure.variant == .figure(systemSymbol: nil))
    #expect(DSLabeledContentStyle.dsFigure(systemSymbol: symbol).variant == .figure(systemSymbol: symbol))
    #expect(DSLabeledContentStyle.dsCardHeader.variant == .cardHeader)
  }
}
