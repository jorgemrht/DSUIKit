@testable import DSUIKit
import SwiftUI
import Testing

struct PressCase: Sendable {
  let isEnabled: Bool
  let isPressed: Bool
  let isGlass: Bool
  let opacity: Double
}

@MainActor
struct CardButtonAndDropZoneTests {
  @Test(arguments: [
    PressCase(isEnabled: true, isPressed: false, isGlass: false, opacity: 1),
    PressCase(isEnabled: true, isPressed: true, isGlass: false, opacity: 0.70),
    PressCase(isEnabled: true, isPressed: true, isGlass: true, opacity: 1),
    PressCase(isEnabled: false, isPressed: false, isGlass: false, opacity: 0.5),
    PressCase(isEnabled: false, isPressed: true, isGlass: true, opacity: 0.5)
  ])
  func `a card button dims when disabled and, unless glass, when pressed`(scenario: PressCase) {
    let opacity = DSCardButtonStyle.opacity(
      isEnabled: scenario.isEnabled,
      isPressed: scenario.isPressed,
      isGlass: scenario.isGlass
    )

    #expect(opacity == scenario.opacity)
  }

  @Test func `a card button passes its card options on`() {
    let style = DSCardButtonStyle.dsCard(.glass, cornerStyle: .capsule, padding: 0, showsBorder: true)

    #expect(style.variant == .glass)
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
  #endif
}
