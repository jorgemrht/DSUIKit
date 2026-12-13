@testable import dsUIkit
import SwiftUI
import Testing

struct BannerSymbolTests {
  @Test(arguments: [
    (DSBannerStyle.success, "dsSuccess", "dsSuccess.label", "dsSuccess.background"),
    (.warning, "dsWarning", "dsWarning.label", "dsWarning.background"),
    (.error, "dsError", "dsError.label", "dsError.background"),
    (.info, "dsInfo", "dsInfo.label", "dsInfo.background")
  ])
  func `banner styles paint with their color family`(
    style: DSBannerStyle,
    symbol: String,
    foreground: String,
    background: String
  ) {
    #expect(described(DSAppearanceColor(style.symbol)) == symbol)
    #expect(described(DSAppearanceColor(style.foreground)) == foreground)
    #expect(described(DSAppearanceColor(style.background)) == background)
  }

  @Test func `banner styles list every case`() {
    #expect(DSBannerStyle.allCases == [.success, .warning, .error, .info])
  }

  @Test func `banner colors follow a custom theme`() {
    var environment = EnvironmentValues()
    environment.dsTheme = DSTheme(colors: DSColorTheme(errorLabel: .mint, infoBackground: .green))
    #expect(DSBannerStyle.info.background.resolve(in: environment) == Color.green.resolve(in: environment))
    #expect(DSBannerStyle.error.foreground.resolve(in: environment) == Color.mint.resolve(in: environment))
  }

  @Test func `app update keeps its values`() throws {
    let url = try #require(URL(string: "https://apps.apple.com"))
    let forced = DSAppUpdate(force: true, url: url)
    #expect(forced.force)
    #expect(forced.url == url)
    #expect(!DSAppUpdate(force: false, url: url).force)
  }

  @Test func `system symbols compare and hash by name`() {
    #expect(DSSystemSymbol("star") == .testStar)
    #expect(DSSystemSymbol(rawValue: "star") == .testStar)
    #expect(DSSystemSymbol.testStar != .testMoon)
    #expect(Set([DSSystemSymbol("star"), DSSystemSymbol(rawValue: "star")]).count == 1)
  }

  @Test func `update texts keep every resource`() {
    let texts = DSUpdateAppTexts(
      title: "title",
      message: "message",
      updateButtonTitle: "update",
      dismissButtonTitle: "dismiss"
    )
    #expect(String(localized: texts.title) == "title")
    #expect(String(localized: texts.message) == "message")
    #expect(String(localized: texts.updateButtonTitle) == "update")
    #expect(String(localized: texts.dismissButtonTitle) == "dismiss")
  }
}
