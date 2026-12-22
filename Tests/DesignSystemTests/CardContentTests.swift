import DSUIKit
import SwiftUI
import Testing

/// A card must not change how the system draws its content. On iOS and tvOS, `glassEffect` turns the separator and the
/// fills below it black in light and white in dark, even with `.identity`, so `swift test` on macOS cannot catch it: run
/// these tests on a simulator.
@MainActor
struct CardContentTests {
  @Test(arguments: DSCardVariant.allCases, [ColorScheme.light, .dark])
  func `the content of a card looks the same as outside it`(variant: DSCardVariant, colorScheme: ColorScheme) throws {
    let outside = try #require(pixels(of: Content(), in: colorScheme))
    let inside = try #require(pixels(of: card(variant, border: .clear), in: colorScheme))
    let empty = try #require(pixels(of: Color.clear, in: colorScheme))

    #expect(inside == outside)
    #expect(outside != empty)
  }

  @Test(arguments: [ColorScheme.light, .dark])
  func `the border of a card is the separator`(colorScheme: ColorScheme) throws {
    let border = try #require(pixels(of: card(.bordered, border: .dsSeparator), in: colorScheme))
    let separator = try #require(pixels(
      of: Content().overlay { Rectangle().strokeBorder(.separator, lineWidth: 1) },
      in: colorScheme
    ))

    #expect(border == separator)
  }

  /// It has no text: the edges of a glyph can differ by one level between two renders of the same view.
  private struct Content: View {
    var body: some View {
      HStack(spacing: 0) {
        Rectangle().fill(.separator)
        Rectangle().fill(.fill)
        Rectangle().fill(.dsSeparator)
        Rectangle().fill(.dsFill)
        Button {} label: { Color.clear.frame(width: .iconSizeL, height: .iconSizeS) }
          .buttonStyle(.bordered)
      }
      .padding(.spacingXXS)
      .frame(width: 240, height: 60)
    }
  }

  private func card(_ variant: DSCardVariant, border: some ShapeStyle) -> some View {
    Content().dsCard(
      variant,
      cornerStyle: .fixed(0),
      padding: 0,
      appearance: DSCardAppearance(filledContainer: .clear, container: .clear, border: border)
    )
  }

  private func pixels(of content: some View, in colorScheme: ColorScheme) -> Data? {
    let renderer = ImageRenderer(content: content
      .frame(width: 240, height: 60)
      .background(colorScheme == .dark ? .black : .white)
      .environment(\.colorScheme, colorScheme))
    return renderer.cgImage?.dataProvider?.data as Data?
  }
}
