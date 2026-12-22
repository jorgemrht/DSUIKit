@testable import DSUIKit
import Foundation
import SwiftUI
import Testing

struct ColorThemeTests {
  private let defaultTheme = DSColorTheme.default

  @Test func `the theme has fifty one roles`() {
    #expect(DSColorRole.allCases.count == 51)
    #expect(Set(DSColorRole.allCases).count == 51)
  }

  @Test(arguments: [
    DSColorRole.label, .labelSecondary, .labelTertiary, .labelQuaternary, .placeholder, .link,
    .background, .backgroundSecondary, .backgroundTertiary,
    .fill, .fillSecondary, .fillTertiary, .fillQuaternary, .fillQuinary, .separator
  ])
  func `a style role does not store a color`(role: DSColorRole) {
    #expect(!role.storesColor)
    #expect(defaultTheme.color(for: role) == nil)
  }

  @Test(arguments: [
    DSColorRole.groupedBackground, .groupedBackgroundSecondary, .separatorOpaque,
    .inverseBackground, .inverseLabel, .inverseAccent, .dimming, .shadow,
    .family(.accent, .base), .family(.accent, .background), .family(.accent, .label), .family(.accent, .prominentLabel),
    .family(.error, .base), .family(.info, .prominentLabel)
  ])
  func `a color role stores a color`(role: DSColorRole) {
    #expect(role.storesColor)
    #expect(defaultTheme.color(for: role) != nil)
  }

  @Test(arguments: [
    (role(.dsLabel), DSColorRole.label),
    (role(.dsLabel.secondary), .labelSecondary),
    (role(.dsLabel.tertiary), .labelTertiary),
    (role(.dsLabel.quaternary), .labelQuaternary),
    (role(.dsPlaceholder), .placeholder),
    (role(.dsLink), .link),
    (role(.dsBackground), .background),
    (role(.dsBackground.secondary), .backgroundSecondary),
    (role(.dsBackground.tertiary), .backgroundTertiary),
    (role(.dsGroupedBackground), .groupedBackground),
    (role(.dsGroupedBackground.secondary), .groupedBackgroundSecondary),
    (role(.dsFill), .fill),
    (role(.dsFill.secondary), .fillSecondary),
    (role(.dsFill.tertiary), .fillTertiary),
    (role(.dsFill.quaternary), .fillQuaternary),
    (role(.dsFill.quinary), .fillQuinary),
    (role(.dsSeparator), .separator),
    (role(.dsSeparator.opaque), .separatorOpaque),
    (role(.dsInverseBackground), .inverseBackground),
    (role(.dsInverseLabel), .inverseLabel),
    (role(.dsInverseAccent), .inverseAccent),
    (role(.dsDimming), .dimming),
    (role(.dsShadow), .shadow),
    (role(.dsAccent), .family(.accent, .base)),
    (role(.dsAccent.background), .family(.accent, .background)),
    (role(.dsAccent.label), .family(.accent, .label)),
    (role(.dsAccent.prominentLabel), .family(.accent, .prominentLabel)),
    (role(.dsSecondaryAccent), .family(.secondaryAccent, .base)),
    (role(.dsSecondaryAccent.background), .family(.secondaryAccent, .background)),
    (role(.dsSecondaryAccent.label), .family(.secondaryAccent, .label)),
    (role(.dsSecondaryAccent.prominentLabel), .family(.secondaryAccent, .prominentLabel)),
    (role(.dsTertiaryAccent), .family(.tertiaryAccent, .base)),
    (role(.dsTertiaryAccent.background), .family(.tertiaryAccent, .background)),
    (role(.dsTertiaryAccent.label), .family(.tertiaryAccent, .label)),
    (role(.dsTertiaryAccent.prominentLabel), .family(.tertiaryAccent, .prominentLabel)),
    (role(.dsError), .family(.error, .base)),
    (role(.dsError.background), .family(.error, .background)),
    (role(.dsError.label), .family(.error, .label)),
    (role(.dsError.prominentLabel), .family(.error, .prominentLabel)),
    (role(.dsSuccess), .family(.success, .base)),
    (role(.dsSuccess.background), .family(.success, .background)),
    (role(.dsSuccess.label), .family(.success, .label)),
    (role(.dsSuccess.prominentLabel), .family(.success, .prominentLabel)),
    (role(.dsWarning), .family(.warning, .base)),
    (role(.dsWarning.background), .family(.warning, .background)),
    (role(.dsWarning.label), .family(.warning, .label)),
    (role(.dsWarning.prominentLabel), .family(.warning, .prominentLabel)),
    (role(.dsInfo), .family(.info, .base)),
    (role(.dsInfo.background), .family(.info, .background)),
    (role(.dsInfo.label), .family(.info, .label)),
    (role(.dsInfo.prominentLabel), .family(.info, .prominentLabel))
  ])
  func `every role is reached through its group and level`(resolved: DSColorRole?, expected: DSColorRole) {
    #expect(resolved == expected)
  }

  @Test(arguments: [role(.dsLabel.quinary), role(.dsError.secondary)])
  func `a level the library does not declare is not a role of its own`(
    resolved: DSColorRole?
  ) {
    #expect(resolved == nil)
  }

  @Test(arguments: [
    (DSColorRole.label, DSSystemStyle.primary),
    (.labelSecondary, .secondary),
    (.labelTertiary, .tertiary),
    (.labelQuaternary, .quaternary),
    (.placeholder, .placeholder),
    (.link, .link),
    (.background, .background),
    (.backgroundSecondary, .backgroundSecondary),
    (.backgroundTertiary, .backgroundTertiary),
    (.fill, .fill),
    (.fillSecondary, .fillSecondary),
    (.fillTertiary, .fillTertiary),
    (.fillQuaternary, .fillQuaternary),
    (.fillQuinary, .fillQuinary),
    (.separator, .separator)
  ])
  func `a style role starts as apple's swiftui style`(role: DSColorRole, expected: DSSystemStyle) {
    #expect(defaultTheme.themeStyle(for: role).map(described) == "system(\(expected))")
    #expect(defaultTheme.color(for: role) == nil)
  }

  @Test(arguments: LibraryColorCase.all)
  func `a role without a swiftui equivalent starts with the library color`(scenario: LibraryColorCase) throws {
    let color = try #require(defaultTheme.color(for: scenario.role))
    #expect(defaultTheme.themeStyle(for: scenario.role) == nil)
    #expect(try isClose(rgba(color, in: .light), hex(scenario.platformLight, opacity: scenario.platformOpacity)))
    #expect(try isClose(rgba(color, in: .dark), hex(scenario.platformDark, opacity: scenario.darkOpacity)))
  }

  @Test(arguments: LibraryColorCase.all)
  func `each library color has four appearances on every idiom it declares`(scenario: LibraryColorCase) throws {
    let entries = try catalogEntries(of: scenario.asset)
    let pairs = try entries.map { try (catalogKey($0), hexValue($0)) }
    let byAppearance = Dictionary(pairs) { first, _ in first }
    #expect(byAppearance.count == entries.count)
    var expected = [
      "universal:": scenario.light,
      "universal:dark": scenario.dark,
      "universal:high": scenario.increasedLight,
      "universal:dark+high": scenario.increasedDark,
      "watch:": scenario.dark
    ]
    if let mac = scenario.mac {
      expected["mac:"] = scenario.light
      expected["mac:dark"] = mac.dark
      expected["mac:high"] = scenario.increasedLight
      expected["mac:dark+high"] = mac.increasedDark
    }
    #expect(byAppearance == expected)
  }

  /// For watchOS the catalog keeps one value of each color set, and without a watch one it is the light one. `swift test`
  /// runs on macOS, so this reads the catalog instead of the color the watch draws.
  @Test(arguments: LibraryColorCase.all)
  func `each library color has its dark value on the watch`(scenario: LibraryColorCase) throws {
    let entries = try catalogEntries(of: scenario.asset)
    let watch = try #require(entries.first { try catalogKey($0) == "watch:" })
    let dark = try #require(entries.first { try catalogKey($0) == "universal:dark" })
    #expect(watch["color"] as? NSDictionary == dark["color"] as? NSDictionary)
  }

  #if os(watchOS)
  @Test(arguments: LibraryColorCase.all)
  func `each library color takes its dark increase contrast value on the watch`(scenario: LibraryColorCase) throws {
    let color = try #require(defaultTheme.color(for: scenario.role))
    var environment = EnvironmentValues()
    environment._colorSchemeContrast = .increased
    let resolved = color.resolve(in: environment)
    let components = [resolved.red, resolved.green, resolved.blue, resolved.opacity]
    #expect(try isClose(components, hex(scenario.increasedDark, opacity: scenario.darkOpacity)))
  }
  #endif

  @Test(arguments: [
    (DSColorFamily.accent, DSLibraryColor.accent),
    (.secondaryAccent, DSLibraryColor.accent),
    (.tertiaryAccent, DSLibraryColor.accent),
    (.error, .red),
    (.success, .green),
    (.warning, .orange),
    (.info, .blue)
  ])
  func `a color family starts from apple's color`(family: DSColorFamily, base: Color) {
    let colors = defaultTheme.colors(of: family)
    #expect(colors.color(for: .base) == base)
    #expect(colors.color(for: .label) == .primary)
    #expect(colors.background == nil)
    #expect(rgba(colors.color(for: .prominentLabel), in: .light) == [1, 1, 1, 1])
    #expect(rgba(colors.color(for: .prominentLabel), in: .dark) == [1, 1, 1, 1])
  }

  @Test(arguments: [
    (ColorScheme.light, [Float(0.5), 0.25, 1, 0.12]),
    (.dark, [0.5, 0.25, 1, 0.24])
  ])
  func `a soft background is its base at twelve percent in light and twenty four in dark`(
    scheme: ColorScheme,
    expected: [Float]
  ) {
    #expect(isClose(rgba(Color(DSSoftBackgroundStyle(base: literalColor)), in: scheme), expected))
  }

  @Test(arguments: DSColorRole.allCases)
  func `setting one role changes only that role`(role: DSColorRole) {
    let theme = DSColorTheme.only(role, .purple)
    #expect(holds(theme, role, .purple))
    for other in DSColorRole.allCases where other != role && !derives(other, from: role) {
      #expect(described(theme, other) == described(defaultTheme, other), "\(other) changed with \(role)")
    }
  }

  @Test(arguments: DSColorFamily.allCases)
  func `the base of a family moves its soft background`(family: DSColorFamily) {
    let moved = DSColorTheme.only(.family(family, .base), literalColor).colors(of: family)
    #expect(isClose(rgba(moved.color(for: .background), in: .light), [0.5, 0.25, 1, 0.12]))
    #expect(isClose(rgba(moved.color(for: .background), in: .dark), [0.5, 0.25, 1, 0.24]))
  }

  @Test(arguments: DSColorFamily.allCases)
  func `a soft background the app sets wins over its base`(family: DSColorFamily) {
    let colors = theme(base: .purple, background: .mint, of: family).colors(of: family)
    #expect(colors.color(for: .background) == .mint)
  }

  @Test(arguments: ThemeValueCase.all)
  func `a theme reads back every color role it was given`(scenario: ThemeValueCase) {
    let theme = DSColorTheme.only(scenario.role, literalColor)
    #expect(isClose(rgba(scenario.value(theme), in: .light), literalRGBA))
    #expect(isClose(rgba(scenario.value(theme), in: .dark), literalRGBA))
  }

  @Test(arguments: ColorStaticCase.all)
  func `a color static follows the theme`(scenario: ColorStaticCase) {
    let theme = DSTheme(colors: DSColorTheme.only(scenario.role, literalColor))
    #expect(isClose(rgba(scenario.color, in: .light, theme: theme), literalRGBA))
    #expect(isClose(rgba(scenario.color, in: .dark, theme: theme), literalRGBA))
  }

  @Test func `a role stored as a color becomes a color with the color initializer`() {
    let theme = DSTheme(colors: DSColorTheme(separatorOpaque: literalColor, shadow: literalColor))
    #expect(isClose(rgba(Color(.dsSeparator.opaque), theme: theme), literalRGBA))
    #expect(isClose(rgba(Color(.dsShadow), theme: theme), literalRGBA))
  }

  @Test(arguments: [
    ChainedCase(role: .label) { DSColorTheme.default.label(Color.purple) },
    ChainedCase(role: .labelSecondary) { DSColorTheme.default.labelSecondary(Color.purple) },
    ChainedCase(role: .labelTertiary) { DSColorTheme.default.labelTertiary(Color.purple) },
    ChainedCase(role: .labelQuaternary) { DSColorTheme.default.labelQuaternary(Color.purple) },
    ChainedCase(role: .placeholder) { DSColorTheme.default.placeholder(Color.purple) },
    ChainedCase(role: .link) { DSColorTheme.default.link(Color.purple) },
    ChainedCase(role: .background) { DSColorTheme.default.background(Color.purple) },
    ChainedCase(role: .backgroundSecondary) { DSColorTheme.default.backgroundSecondary(Color.purple) },
    ChainedCase(role: .backgroundTertiary) { DSColorTheme.default.backgroundTertiary(Color.purple) },
    ChainedCase(role: .fill) { DSColorTheme.default.fill(Color.purple) },
    ChainedCase(role: .fillSecondary) { DSColorTheme.default.fillSecondary(Color.purple) },
    ChainedCase(role: .fillTertiary) { DSColorTheme.default.fillTertiary(Color.purple) },
    ChainedCase(role: .fillQuaternary) { DSColorTheme.default.fillQuaternary(Color.purple) },
    ChainedCase(role: .fillQuinary) { DSColorTheme.default.fillQuinary(Color.purple) },
    ChainedCase(role: .separator) { DSColorTheme.default.separator(Color.purple) }
  ])
  func `a chained method sets its own style role`(scenario: ChainedCase) {
    let theme = scenario.theme()
    #expect(theme.themeStyle(for: scenario.role).map(described) == "color(purple)")
  }

  @Test func `a chained method accepts any shape style`() {
    let theme = DSColorTheme.default.separator(.fill.secondary)
    #expect(theme.themeStyle(for: .separator).map(described) == "custom")
  }

  @Test func `the environment shares the default theme`() {
    #expect(EnvironmentValues().dsTheme.colors.themeStyle(for: .fill).map(described) == "system(fill)")
  }
}

private func role(_ style: some ShapeStyle) -> DSColorRole? {
  (style as? any DSRoleShapeStyle)?.role
}

private func derives(_ role: DSColorRole, from changed: DSColorRole) -> Bool {
  guard case let .family(family, .background) = role else { return false }
  return changed == .family(family, .base)
}

private func described(_ theme: DSColorTheme, _ role: DSColorRole) -> String {
  if let color = theme.color(for: role) {
    return described(color)
  }
  return theme.themeStyle(for: role).map(described) ?? "missing"
}

private func holds(_ theme: DSColorTheme, _ role: DSColorRole, _ color: Color) -> Bool {
  if let stored = theme.color(for: role) {
    return described(stored) == described(color)
  }
  return theme.themeStyle(for: role).map(described) == "color(\(color))"
}

private func described(_ color: Color) -> String {
  "\(rgba(color, in: .light)) \(rgba(color, in: .dark))"
}

private func theme(base: Color, background: Color, of family: DSColorFamily) -> DSColorTheme {
  switch family {
  case .accent: DSColorTheme(accent: base, accentBackground: background)
  case .secondaryAccent: DSColorTheme(secondaryAccent: base, secondaryAccentBackground: background)
  case .tertiaryAccent: DSColorTheme(tertiaryAccent: base, tertiaryAccentBackground: background)
  case .error: DSColorTheme(error: base, errorBackground: background)
  case .success: DSColorTheme(success: base, successBackground: background)
  case .warning: DSColorTheme(warning: base, warningBackground: background)
  case .info: DSColorTheme(info: base, infoBackground: background)
  }
}

private func hex(_ value: String, opacity: Float) throws -> [Float] {
  let number = try #require(Int(value, radix: 16))
  return [
    Float((number >> 16) & 0xFF) / 255,
    Float((number >> 8) & 0xFF) / 255,
    Float(number & 0xFF) / 255,
    opacity
  ]
}

private func catalogEntries(of asset: String) throws -> [[String: Any]] {
  let url = URL(filePath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
    .deletingLastPathComponent()
    .appending(path: "Sources/DesignSystem/Theme/Resources/Colors.xcassets/\(asset).colorset/Contents.json")
  let data = try Data(contentsOf: url)
  let json = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
  return try #require(json["colors"] as? [[String: Any]])
}

private func catalogKey(_ entry: [String: Any]) throws -> String {
  let idiom = try #require(entry["idiom"] as? String)
  let appearances = entry["appearances"] as? [[String: String]] ?? []
  let names = appearances.compactMap { appearance in
    switch (appearance["appearance"], appearance["value"]) {
    case ("luminosity", "dark"): "dark"
    case ("contrast", "high"): "high"
    default: nil
    }
  }
  return "\(idiom):\(names.joined(separator: "+"))"
}

private func hexValue(_ entry: [String: Any]) throws -> String {
  let color = try #require(entry["color"] as? [String: Any])
  let components = try #require(color["components"] as? [String: String])
  return try ["red", "green", "blue"]
    .map { try #require(components[$0]).replacingOccurrences(of: "0x", with: "") }
    .joined()
}
