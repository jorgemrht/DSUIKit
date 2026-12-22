@testable import DSUIKit
import SwiftUI
import Testing

struct BannerSymbolTests {
  @Test(arguments: [
    (DSBannerVariant.success, "dsSuccess", "dsSuccess.label", "dsSuccess.background"),
    (.warning, "dsWarning", "dsWarning.label", "dsWarning.background"),
    (.error, "dsError", "dsError.label", "dsError.background"),
    (.info, "dsInfo", "dsInfo.label", "dsInfo.background")
  ])
  func `banner styles paint with their color family`(
    style: DSBannerVariant,
    symbol: String,
    foreground: String,
    background: String
  ) {
    #expect(described(DSAppearanceColor(style.symbol)) == symbol)
    #expect(described(DSAppearanceColor(style.foreground)) == foreground)
    #expect(described(DSAppearanceColor(style.background)) == background)
  }

  @Test func `banner styles list every case`() {
    #expect(DSBannerVariant.allCases == [.success, .warning, .error, .info])
  }

  @Test func `banner colors follow a custom theme`() {
    var environment = EnvironmentValues()
    environment.dsTheme = DSTheme(colors: DSColorTheme(errorLabel: .mint, infoBackground: .green))
    #expect(DSBannerVariant.info.background.resolve(in: environment) == Color.green.resolve(in: environment))
    #expect(DSBannerVariant.error.foreground.resolve(in: environment) == Color.mint.resolve(in: environment))
  }
}
