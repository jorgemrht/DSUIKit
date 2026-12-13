@testable import dsUIkit
import SwiftUI
import Testing

struct CardVariantCase {
  let variant: DSCardVariant
  let container: String
  let outline: String?
  let hasShadow: Bool
}

struct CardModelTests {
  private let standard = DSCardAppearance.standard

  @Test func `variants list every case`() {
    #expect(DSCardVariant.allCases == [.filled, .elevated, .outlined])
  }

  @Test(arguments: [
    CardVariantCase(variant: .filled, container: "dsBackground.secondary", outline: nil, hasShadow: false),
    CardVariantCase(variant: .elevated, container: "dsGroupedBackground.secondary", outline: nil, hasShadow: true),
    CardVariantCase(
      variant: .outlined,
      container: "dsGroupedBackground.secondary",
      outline: "dsSeparator",
      hasShadow: false
    )
  ])
  func `standard appearance paints each variant with its roles`(scenario: CardVariantCase) {
    #expect(described(standard.containerColor(for: scenario.variant)) == scenario.container)
    #expect(standard.outlineColor(for: scenario.variant).map(described) == scenario.outline)
    #expect((standard.shadow(for: scenario.variant) != nil) == scenario.hasShadow)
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

  @Test func `the inherited appearance is the standard one by default`() {
    let appearance = EnvironmentValues().dsCardAppearance
    #expect(described(appearance.filledContainer) == "dsBackground.secondary")
  }

  @Test func `the grouped appearance fills cards with the grouped background`() {
    #expect(described(DSCardAppearance.grouped.filledContainer) == "dsGroupedBackground.secondary")
    #expect(described(DSFormStyle.section.filledContainer) == "dsGroupedBackground.secondary")
  }
}
