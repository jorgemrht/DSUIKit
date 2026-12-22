@testable import DSUIKit
import SwiftUI
import Testing

struct CardVariantCase {
  let variant: DSCardVariant
  let container: String
  let border: String?
  let hasShadow: Bool
}

struct CardModelTests {
  private let defaultAppearance = DSCardAppearance.default

  @Test func `variants list every case`() {
    #expect(DSCardVariant.allCases == [.filled, .elevated, .bordered, .glass])
  }

  @Test(arguments: [
    CardVariantCase(variant: .filled, container: "dsBackground.secondary", border: nil, hasShadow: false),
    CardVariantCase(variant: .elevated, container: "dsGroupedBackground.secondary", border: nil, hasShadow: true),
    CardVariantCase(
      variant: .bordered,
      container: "dsGroupedBackground.secondary",
      border: "dsSeparator",
      hasShadow: false
    )
  ])
  func `default appearance paints each variant with its roles`(scenario: CardVariantCase) {
    #expect(described(defaultAppearance.containerColor(for: scenario.variant)) == scenario.container)
    #expect(defaultAppearance.borderColor(for: scenario.variant, showsBorder: false).map(described) == scenario.border)
    #expect((defaultAppearance.shadow(for: scenario.variant) != nil) == scenario.hasShadow)
  }

  @Test(arguments: DSCardVariant.allCases)
  func `a card shows the border when asked`(variant: DSCardVariant) {
    #expect(defaultAppearance.borderColor(for: variant, showsBorder: true).map(described) == "dsSeparator")
  }

  @Test func `a glass card has no shadow`() {
    #expect(defaultAppearance.shadow(for: .glass) == nil)
  }

  @Test func `the raised shadow is the loading card shadow`() {
    let shadow = DSShadow.raised
    #expect(shadow.radius == 5)
    #expect(shadow.y == 5)
    #expect(shadow.x == 0)
    #expect(rgba(shadow.color) == rgba(Color(.sRGBLinear, white: 0, opacity: 0.33)))
  }

  @Test(arguments: [DSShadow.raised, .floating])
  func `the shadows take the theme shadow color`(shadow: DSShadow) {
    let theme = DSTheme(colors: DSColorTheme(shadow: .purple))
    #expect(rgba(shadow.color, theme: theme) == rgba(.purple))
  }

  @Test func `the inherited variant is filled by default`() {
    #expect(EnvironmentValues().dsCardVariant == .filled)
  }

  @Test func `no card appearance is inherited by default`() {
    #expect(EnvironmentValues().dsCardAppearance == nil)
  }

  @Test func `a card without an appearance is filled with the secondary background`() {
    #expect(described(DSCardAppearance.default.filledContainer) == "dsBackground.secondary")
  }

  @Test func `the grouped appearance fills cards with the grouped background`() {
    #expect(described(DSCardAppearance.grouped.filledContainer) == "dsGroupedBackground.secondary")
  }

  @Test(arguments: [DSCardVariant.filled, .elevated, .bordered])
  func `a tinted card paints the surface of every opaque variant`(variant: DSCardVariant) {
    #expect(described(DSCardAppearance.tinted(.dsInfo).containerColor(for: variant)) == "dsInfo")
  }

  @Test func `only a tinted appearance tints glass`() {
    #expect(DSCardAppearance.default.glassTint == nil)
    #expect(DSCardAppearance.grouped.glassTint == nil)
    #expect(DSCardAppearance.tinted(.dsInfo).glassTint.map(described) == "dsInfo")
  }

  @Test func `an appearance that sets one color keeps the default for the others`() {
    let appearance = DSCardAppearance(border: .dsError)

    #expect(described(appearance.filledContainer) == "dsBackground.secondary")
    #expect(described(appearance.container) == "dsGroupedBackground.secondary")
    #expect(described(appearance.border) == "dsError")
  }
}
