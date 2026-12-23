@testable import DSUIKit
import SwiftUI
import Testing

struct WindowBackgroundTests {
  private static let theme = DSColorTheme(
    groupedBackground: .mint,
    groupedBackgroundSecondary: .purple,
    groupedBackgroundTertiary: .orange
  )

  @Test(arguments: [DSCardVariant.shadow, .bordered])
  func `the default card lets the window show through on visionOS`(variant: DSCardVariant) {
    let background = DSCardAppearance.default.backgroundColor(for: variant).overWindow(in: .default)
    #if os(visionOS)
    #expect(described(background) == "custom")
    #else
    #expect(described(background) == "dsGroupedBackground.secondary")
    #endif
  }

  @Test func `the default grouped background is the window's own on visionOS`() {
    let background = DSAppearanceColor(.dsGroupedBackground).overWindow(in: .default)
    #if os(visionOS)
    #expect(described(background) == "none")
    #else
    #expect(described(background) == "dsGroupedBackground")
    #endif
  }

  @Test func `the default tertiary grouped background is a material on visionOS`() {
    let background = DSAppearanceColor(.dsGroupedBackground.tertiary).overWindow(in: .default)
    #if os(visionOS)
    #expect(described(background) == "custom")
    #else
    #expect(described(background) == "dsGroupedBackground.tertiary")
    #endif
  }

  @Test func `a grouped background the theme sets is painted on every platform`() throws {
    let theme = DSTheme(colors: Self.theme)
    let background = DSAppearanceColor(.dsGroupedBackground).overWindow(in: Self.theme)
    let secondary = DSCardAppearance.default.backgroundColor(for: .bordered).overWindow(in: Self.theme)
    let tertiary = DSAppearanceColor(.dsGroupedBackground.tertiary).overWindow(in: Self.theme)

    #expect(try rgba(background, theme: theme) == rgba(.mint))
    #expect(try rgba(secondary, theme: theme) == rgba(.purple))
    #expect(try rgba(tertiary, theme: theme) == rgba(.orange))
  }

  @Test func `a color the app passes is painted on every platform`() throws {
    let background = DSCardAppearance.tinted(Color.orange).backgroundColor(for: .shadow).overWindow(in: .default)
    #expect(try rgba(background) == rgba(.orange))
  }
}
