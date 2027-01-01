@testable import DSUIKit
import SwiftUI
import Testing

struct BannerSymbolTests {
  @Test(arguments: [
    (DSStatus.success, "dsSuccess", "dsSuccess.label", "dsSuccess.background"),
    (.warning, "dsWarning", "dsWarning.label", "dsWarning.background"),
    (.error, "dsError", "dsError.label", "dsError.background"),
    (.info, "dsInfo", "dsInfo.label", "dsInfo.background")
  ])
  func `a status paints a banner with its color family`(
    status: DSStatus,
    symbol: String,
    foreground: String,
    background: String
  ) {
    #expect(described(DSAppearanceColor(status.symbol)) == symbol)
    #expect(described(DSAppearanceColor(status.foreground)) == foreground)
    #expect(described(DSAppearanceColor(status.background)) == background)
  }

  @Test func `a banner over apple's bar draws its symbol in the color of its text`() {
    let opaque = DSColorTheme(background: .black)
    #expect(DSStatus.error.bannerSymbol(in: opaque) == .dsError)
    #expect(described(DSStatus.surface(in: opaque)) == "dsBackground")
    #if os(visionOS)
    #expect(DSStatus.error.bannerSymbol(in: .default) == .dsError.label)
    #expect(described(DSStatus.surface(in: .default)) == "custom")
    #else
    #expect(DSStatus.error.bannerSymbol(in: .default) == .dsError)
    #expect(described(DSStatus.surface(in: .default)) == "dsBackground")
    #endif
  }

  @MainActor
  @Test func `a banner paints a column beside it on every platform but visionOS`() throws {
    let theme = DSTheme(colors: DSColorTheme(background: .green, errorBackground: .green))
    let content = Color.clear
      .frame(width: 60, height: 40)
      .frame(maxWidth: .infinity)
      .dsBanner(.error)
      .dsTheme(theme)
      .safeAreaInset(edge: .leading, spacing: 0) { Color.clear.frame(width: 80) }
      .frame(width: 200, height: 40)
      .background(.black)
    let image = try #require(ImageRenderer(content: content).cgImage)
    let bytes = try Array(#require(image.dataProvider?.data as Data?))
    let row = image.height / 2 * image.bytesPerRow
    let pixel = image.bitsPerPixel / 8

    func isPainted(_ x: Int) -> Bool {
      bytes[row + x * pixel + 1] > 100
    }
    #expect(isPainted(150))
    #if os(visionOS)
    #expect(!isPainted(20))
    #else
    #expect(isPainted(20))
    #endif
  }

  @Test(arguments: [
    (DSStatus.success, "checkmark.circle"),
    (.warning, "exclamationmark.triangle"),
    (.error, "exclamationmark.octagon"),
    (.info, "info.circle")
  ])
  func `a status has a symbol of its own, so it is not only a color`(status: DSStatus, symbol: String) {
    #expect(status.systemSymbol.rawValue == symbol)
  }

  @MainActor
  @Test(arguments: DSStatus.allCases)
  func `a banner without a symbol draws the one of its status`(status: DSStatus) throws {
    let banner = try Self.pixels(DSBanner("Saved", status: status))
    let withSymbol = try Self.pixels(DSBanner("Saved", status: status, systemSymbol: status.systemSymbol))
    let withAnother = try Self.pixels(DSBanner("Saved", status: status, systemSymbol: .testStar))

    #expect(banner == withSymbol)
    #expect(banner != withAnother)
  }

  @Test func `a banner is announced with its status before its message`() {
    let message: LocalizedStringResource = "No connection"
    let locale = Locale(identifier: "en")

    #expect(String(message.announcement(after: "Error", in: locale).characters) == "Error, No connection")
    #expect(String(message.announcement(after: nil, in: locale).characters) == "No connection")
  }

  @MainActor
  private static func pixels(_ banner: DSBanner) throws -> Pixels {
    try Rendering(banner, width: 300, height: 100).pixels
  }

  @Test func `statuses list every case`() {
    #expect(DSStatus.allCases == [.success, .warning, .error, .info])
  }

  @Test func `banner colors follow a custom theme`() {
    var environment = EnvironmentValues()
    environment.dsTheme = DSTheme(colors: DSColorTheme(errorLabel: .mint, infoBackground: .green))
    #expect(DSStatus.info.background.resolve(in: environment) == Color.green.resolve(in: environment))
    #expect(DSStatus.error.foreground.resolve(in: environment) == Color.mint.resolve(in: environment))
  }
}
