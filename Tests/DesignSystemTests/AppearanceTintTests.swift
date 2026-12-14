@testable import dsUIkit
import SwiftUI
import Testing

struct AppearanceTintTests {
  private static let tints: [Color] = [.mint, .purple, .orange]

  @Test(arguments: tints)
  func `a tinted card uses the color for its filled container`(tint: Color) throws {
    #expect(try rgba(DSCardAppearance.tinted(tint).filledContainer) == rgba(tint))
  }

  @Test(arguments: tints)
  func `a tinted text field uses the color for its focus indicator`(tint: Color) throws {
    #expect(try rgba(DSTextFieldAppearance.tinted(tint).focusedIndicator) == rgba(tint))
  }

  @Test(arguments: tints)
  func `a tinted skeleton keeps its color`(tint: Color) {
    #expect(DSSkeletonAppearance.tinted(tint).tint.map { rgba($0) } == rgba(tint))
  }

  @Test func `the default appearances keep the original colors`() {
    #expect(described(DSCardAppearance.default.filledContainer) == "dsBackground.secondary")
    #expect(described(DSTextFieldAppearance.default.focusedIndicator) == "dsAccent")
    #expect(DSSkeletonAppearance.default.tint == nil)
  }
}
