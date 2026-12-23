@testable import DSUIKit
import SwiftUI
import Testing

struct PressCase: Sendable {
  let isEnabled: Bool
  let isPressed: Bool
  let opacity: Double
}

@MainActor
struct CardButtonAndDropZoneTests {
  @Test(arguments: [
    PressCase(isEnabled: true, isPressed: false, opacity: 1),
    PressCase(isEnabled: true, isPressed: true, opacity: 0.70),
    PressCase(isEnabled: false, isPressed: false, opacity: 0.5),
    PressCase(isEnabled: false, isPressed: true, opacity: 0.5)
  ])
  func `a card button dims when disabled and when pressed`(scenario: PressCase) {
    let opacity = DSCardButtonStyle.opacity(isEnabled: scenario.isEnabled, isPressed: scenario.isPressed)

    #expect(opacity == scenario.opacity)
  }

  @Test func `a card button passes its card options on`() {
    let style = DSCardButtonStyle.dsCard(.shadow, cornerStyle: .capsule, padding: 0, showsBorder: true)

    #expect(style.variant == .shadow)
    #expect(style.cornerStyle == .capsule)
    #expect(style.padding == 0)
    #expect(style.showsBorder)
    #expect(DSCardButtonStyle.dsCard.variant == nil)
  }

  #if !os(tvOS) && !os(watchOS)
  @Test func `a drop zone is targeted while a drop is over it`() {
    #expect(DSDropZonePhase.isTargeted(.entering))
    #expect(DSDropZonePhase.isTargeted(.active))
    #expect(!DSDropZonePhase.isTargeted(.exiting))
    #expect(!DSDropZonePhase.isTargeted(.ended(.copy)))
  }

  @Test func `the border of a targeted drop zone changes more than its color`() {
    #expect(DSDropZonePhase.border(isTargeted: false) == StrokeStyle(lineWidth: 1.5, dash: [5]))
    #expect(DSDropZonePhase.border(isTargeted: true) == StrokeStyle(lineWidth: 3))
  }
  #endif
}
