@testable import dsUIkit
import SwiftUI
import Testing

struct CustomThemeTests {
  @Test func `every key of the custom palette names a role`() {
    let rolePaths = Set(DSColorRole.allCases.map(path))
    #expect(Set(DSColorTheme.customPalette.keys).subtracting(rolePaths).isEmpty)
  }

  @Test(arguments: DSColorRole.allCases.filter { DSColorTheme.customPalette[path($0)] != nil })
  func `the custom theme stores each palette color in its own role`(role: DSColorRole) throws {
    let expected = try #require(DSColorTheme.customPalette[path(role)])
    #expect(storedColor(of: role, in: .custom) == expected)
  }
}

private func storedColor(of role: DSColorRole, in theme: DSColorTheme) -> Color? {
  if let color = theme.color(for: role) {
    return color
  }
  guard case let .color(color) = theme.themeStyle(for: role) else { return nil }
  return color
}
