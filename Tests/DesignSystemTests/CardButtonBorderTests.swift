#if !os(tvOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct CardButtonBorderTests {
  @Test(arguments: DSCardVariant.allCases, [DSCornerStyle.fixed(20), .capsule, .concentric(minimum: 20)])
  func `a card that is a button draws a border when the person asks for it`(
    variant: DSCardVariant,
    cornerStyle: DSCornerStyle
  ) throws {
    let button = Button {} label: { Color.clear }.buttonStyle(.dsCard(variant, cornerStyle: cornerStyle))

    #expect(try pixels(of: button, showsBorders: true) != pixels(of: button, showsBorders: false))
  }

  @Test func `a card that is not a button draws no border when the person asks for borders`() throws {
    let card = Color.clear.dsCard()

    #expect(try pixels(of: card, showsBorders: true) == pixels(of: card, showsBorders: false))
  }

  private func pixels(of content: some View, showsBorders: Bool) throws -> Pixels {
    try Rendering(content.environment(\._accessibilityShowButtonShapes, showsBorders), width: 100, height: 100).pixels
  }
}
#endif
