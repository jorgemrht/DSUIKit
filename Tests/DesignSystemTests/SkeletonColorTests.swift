@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct SkeletonColorTests {
  #if os(visionOS)
  private static let dim = 0.8
  #else
  private static let dim = 0.4
  #endif

  @Test(arguments: [ColorScheme.light, .dark])
  func `a skeleton tinted with the accent takes apple's accent`(colorScheme: ColorScheme) throws {
    let accent = Color.white.colorMultiply(DSLibraryColor.accent).mask { Color.black.opacity(Self.dim) }
    let expected = try Rendering(accent, width: 40, height: 40, colorScheme: colorScheme).color(x: 0.9, y: 0.5)
    let skeleton = try color(.tinted(.dsAccent), in: colorScheme)

    for (channel, expectedChannel) in zip(skeleton, expected) {
      #expect(abs(channel - expectedChannel) <= 2)
    }
  }

  @Test func `a skeleton tinted with the accent takes the accent of the theme`() throws {
    let theme = DSTheme(colors: DSColorTheme(accent: .green))
    let accent = try color(.tinted(.dsAccent), theme: theme)
    #expect(accent[1] > accent[0] + 20)
  }

  @Test func `the shimmer dims a skeleton less on visionOS`() throws {
    let opacity = try color(.default)[3]
    #if os(visionOS)
    #expect(opacity > 190)
    #else
    #expect(opacity > 90 && opacity < 190)
    #endif
  }

  private func color(
    _ appearance: DSSkeletonAppearance,
    in colorScheme: ColorScheme = .light,
    theme: DSTheme = .default
  ) throws -> [Int] {
    let content = Color.white.dsSkeleton(true, appearance: appearance).dsTheme(theme)
    return try Rendering(content, width: 40, height: 40, colorScheme: colorScheme).color(x: 0.9, y: 0.5)
  }
}
