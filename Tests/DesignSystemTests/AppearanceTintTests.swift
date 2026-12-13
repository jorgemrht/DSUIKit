@testable import dsUIkit
import SwiftUI
import Testing

struct AppearanceTintTests {
  private static let tints: [Color] = [.mint, .purple, .orange]

  @Test(arguments: tints)
  func `a tinted toggle uses the color for its on track`(tint: Color) throws {
    #expect(try rgba(DSToggleAppearance.tinted(tint).onTrack) == rgba(tint))
  }

  @Test func `a toggle tinted with a role keeps the role on and when disabled`() {
    let appearance = DSToggleAppearance.tinted(.dsSuccess)
    #expect(described(appearance.onTrack) == "dsSuccess")
    #expect(described(appearance.disabledOnTrack) == "dsSuccess")
  }

  @Test(arguments: tints)
  func `a tinted progress uses the color for its indicator`(tint: Color) throws {
    #expect(try rgba(DSProgressAppearance.tinted(tint).indicator) == rgba(tint))
  }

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

  @Test func `the standard appearances keep the original colors`() {
    #expect(described(DSToggleAppearance.standard.onTrack) == "dsAccent")
    #expect(described(DSProgressAppearance.standard.indicator) == "dsAccent")
    #expect(described(DSCardAppearance.standard.filledContainer) == "dsBackground.secondary")
    #expect(described(DSTextFieldAppearance.standard.focusedIndicator) == "dsAccent")
    #expect(DSSkeletonAppearance.standard.tint == nil)
  }
}
