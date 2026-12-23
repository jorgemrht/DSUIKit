@testable import DSUIKit
import SwiftUI
import Testing

struct CardVariantCase {
  let variant: DSCardVariant
  let background: String
  let border: String?
  let hasShadow: Bool
}

struct CardModelTests {
  private let defaultAppearance = DSCardAppearance.default

  @Test func `variants list every case`() {
    #expect(DSCardVariant.allCases == [.background, .shadow, .bordered])
  }

  @Test(arguments: [
    CardVariantCase(variant: .background, background: "dsBackground.secondary", border: nil, hasShadow: false),
    CardVariantCase(variant: .shadow, background: "dsGroupedBackground.secondary", border: nil, hasShadow: true),
    CardVariantCase(
      variant: .bordered,
      background: "dsGroupedBackground.secondary",
      border: "dsSeparator",
      hasShadow: false
    )
  ])
  func `default appearance paints each variant with its roles`(scenario: CardVariantCase) {
    #expect(described(defaultAppearance.backgroundColor(for: scenario.variant)) == scenario.background)
    #expect(defaultAppearance.borderColor(for: scenario.variant, showsBorder: false).map(described) == scenario.border)
    #expect((defaultAppearance.shadow(for: scenario.variant) != nil) == scenario.hasShadow)
  }

  @Test(arguments: DSCardVariant.allCases)
  func `a card shows the border when asked`(variant: DSCardVariant) {
    #expect(defaultAppearance.borderColor(for: variant, showsBorder: true).map(described) == "dsSeparator")
  }

  @Test func `the raised shadow is the loading card shadow`() {
    let shadow = DSShadow.raised
    #expect(shadow.radius == 5)
    #expect(shadow.y == 5)
    #expect(shadow.x == 0)
    #expect(rgba(shadow.color) == rgba(Color(.sRGBLinear, white: 0, opacity: 0.33)))
  }

  @Test func `the raised shadow takes the theme shadow color`() {
    let theme = DSTheme(colors: DSColorTheme(shadow: .purple))
    #expect(rgba(DSShadow.raised.color, theme: theme) == rgba(.purple))
  }

  @Test func `the inherited variant is a background by default`() {
    #expect(EnvironmentValues().dsCardVariant == .background)
  }

  @Test func `no card appearance is inherited by default`() {
    #expect(EnvironmentValues().dsCardAppearance == nil)
  }

  @Test func `a card without an appearance is filled with the secondary background`() {
    #expect(described(DSCardAppearance.default.background) == "dsBackground.secondary")
  }

  @Test func `the grouped appearance fills cards with the grouped background`() {
    #expect(described(DSCardAppearance.grouped.background) == "dsGroupedBackground.secondary")
  }

  @Test(arguments: DSCardVariant.allCases)
  func `a tinted card paints the background of every variant`(variant: DSCardVariant) {
    #expect(described(DSCardAppearance.tinted(.dsInfo).backgroundColor(for: variant)) == "dsInfo")
  }

  @Test func `an appearance that sets one color keeps the default for the others`() {
    let appearance = DSCardAppearance(border: .dsError)

    #expect(described(appearance.background) == "dsBackground.secondary")
    #expect(described(appearance.secondaryBackground) == "dsGroupedBackground.secondary")
    #expect(described(appearance.border) == "dsError")
  }

  nonisolated private static var defaultPadding: CGFloat {
    #if os(watchOS)
    12
    #else
    24
    #endif
  }

  @MainActor
  @Test(arguments: [(nil, defaultPadding), (CGFloat.spacingS, .spacingS)] as [(CGFloat?, CGFloat)])
  func `a card leaves a smaller margin on the watch unless it is given one`(padding: CGFloat?, expected: CGFloat) throws {
    let log = FrameLog()
    let content = Color.clear.logsFrame("content", in: log)
    let card = Group {
      if let padding {
        content.dsCard(padding: padding)
      } else {
        content.dsCard()
      }
    }
    _ = try #require(ImageRenderer(content: card.logsFrame("card", in: log).frame(width: 150, height: 100)).cgImage)

    #expect(try #require(log.frames["content"]) == #require(log.frames["card"]).insetBy(dx: expected, dy: expected))
  }

  @MainActor
  @Test func `a card button has the margin of a card`() {
    #expect(DSCardButtonStyle.dsCard.padding == Self.defaultPadding)
    #expect(DSCardButtonStyle.dsCard(padding: .spacingS).padding == .spacingS)
  }
}
