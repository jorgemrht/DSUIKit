@testable import DSUIKit
import SwiftUI
import Testing

struct ThemeCycleTests {
  @Test(arguments: [
    (DSColorFamily.accent, DSLibraryColor.accent),
    (.secondaryAccent, DSLibraryColor.accent),
    (.tertiaryAccent, DSLibraryColor.accent),
    (.error, .red),
    (.success, .green),
    (.warning, .orange),
    (.info, .blue)
  ])
  func `a family base set to its own role falls back to apple's color`(family: DSColorFamily, base: Color) {
    let ownRole = Color(DSColorFamilyShapeStyle(family: family, member: .base))
    let theme = DSTheme(colors: theme(settingBaseOf: family, to: ownRole))
    #expect(rgba(ownRole, theme: theme) == rgba(base))
  }

  @Test func `two families set to each other fall back to apple's color`() {
    let theme = DSTheme(colors: DSColorTheme(accent: .dsSecondaryAccent, secondaryAccent: .dsAccent))
    #expect(rgba(.dsAccent, theme: theme) == rgba(DSLibraryColor.accent))
  }

  @Test(arguments: [(ColorScheme.light, Float(0.12)), (.dark, 0.24)])
  func `a soft background follows a base that points at itself`(scheme: ColorScheme, opacity: Float) {
    let theme = DSTheme(colors: DSColorTheme(error: .dsError))
    var expected = rgba(.red, in: scheme)
    expected[3] = opacity
    #expect(isClose(rgba(.dsErrorBackground, in: scheme, theme: theme), expected))
  }

  @Test func `a style role set to itself resolves without looping`() {
    let colors = DSColorTheme().label(.dsLabel)
    #expect(colors.themeStyle(for: .label).map(described) == "role(dsLabel)")
    var environment = EnvironmentValues()
    environment.dsTheme = DSTheme(colors: colors)
    _ = DSLabelShapeStyle.dsLabel.resolve(in: environment)
  }

  @Test func `a style role can point at another role`() {
    let colors = DSColorTheme().fill(.dsError)
    #expect(colors.themeStyle(for: .fill).map(described) == "role(dsError)")
  }

  private func theme(settingBaseOf family: DSColorFamily, to color: Color) -> DSColorTheme {
    switch family {
    case .accent: DSColorTheme(accent: color)
    case .secondaryAccent: DSColorTheme(secondaryAccent: color)
    case .tertiaryAccent: DSColorTheme(tertiaryAccent: color)
    case .error: DSColorTheme(error: color)
    case .success: DSColorTheme(success: color)
    case .warning: DSColorTheme(warning: color)
    case .info: DSColorTheme(info: color)
    }
  }
}
