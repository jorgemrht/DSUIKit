@testable import dsUIkit
import SwiftUI
import Testing

struct AppearanceColorTests {
  @Test(arguments: [
    (DSAppearanceColor(.dsFill.tertiary), "dsFill.tertiary"),
    (DSAppearanceColor(.dsError.background), "dsError.background"),
    (DSAppearanceColor(.dsAccent, opacity: 0.5), "dsAccent@0.50"),
    (DSAppearanceColor(DSAppearanceColor(.dsAccent, opacity: 0.5), opacity: 0.5), "dsAccent@0.25"),
    (DSAppearanceColor(Color.purple), "color(purple)"),
    (DSAppearanceColor(literalColor, opacity: 0.5), "color(#8040FFFF)@0.50"),
    (DSAppearanceColor(Color.purple.gradient), "custom"),
    (DSAppearanceColor(Color.clear), "none")
  ])
  func `an appearance color keeps the role it was built from`(color: DSAppearanceColor, expected: String) {
    #expect(described(color) == expected)
  }

  @Test(arguments: [ColorScheme.light, .dark])
  func `a color role gives a color that follows the theme`(scheme: ColorScheme) throws {
    let color = try #require(DSAppearanceColor(.dsError).color)
    let theme = DSTheme(colors: DSColorTheme(error: literalColor))
    #expect(isClose(rgba(color, in: scheme, theme: theme), literalRGBA))
  }

  @Test func `a color keeps its opacity when it is read`() throws {
    let color = try #require(DSAppearanceColor(literalColor, opacity: 0.5).color)
    #expect(isClose(rgba(color), [0.5, 0.25, 1, 0.5]))
  }

  @Test(arguments: [
    (DSAppearanceColor(.dsFill.tertiary), nil),
    (DSAppearanceColor(Color.purple.gradient), nil),
    (DSAppearanceColor(Color.purple), Color.purple)
  ] as [(DSAppearanceColor, Color?)])
  func `only a color or a color role gives a color`(color: DSAppearanceColor, expected: Color?) {
    #expect(color.color == expected)
  }
}
