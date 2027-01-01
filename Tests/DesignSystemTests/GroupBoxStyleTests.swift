#if !os(tvOS) && !os(watchOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct GroupBoxStyleTests {
  @Test(arguments: DSCardVariant.allCases, [ColorScheme.light, .dark])
  func `a group box looks like a card with its title above the content`(
    variant: DSCardVariant,
    colorScheme: ColorScheme
  ) throws {
    let box = try pixels(of: GroupBox { Block() } label: { Title() }.groupBoxStyle(.ds(variant)), in: colorScheme)
    let card = try pixels(of: VStack(alignment: .leading, spacing: .spacingXXS) {
      Title()
      Block()
    }.dsCard(variant), in: colorScheme)
    let untitled = try pixels(of: Block().dsCard(variant), in: colorScheme)

    #expect(box == card)
    #expect(box != untitled)
  }

  @Test func `a group box without a title leaves no space for it`() throws {
    let box = try pixels(of: GroupBox { Block() }.groupBoxStyle(.ds(.bordered)), in: .light)
    #expect(try box == pixels(of: Block().dsCard(.bordered), in: .light))
  }

  @Test func `a group box takes the variant around it`() throws {
    let box = GroupBox { Block() } label: { Title() }
    let inherited = try pixels(of: box.groupBoxStyle(.ds).dsCardVariant(.bordered), in: .light)
    #expect(try inherited == pixels(of: box.groupBoxStyle(.ds(.bordered)), in: .light))
    #expect(try inherited != pixels(of: box.groupBoxStyle(.ds), in: .light))
  }

  @Test func `a group box paints the background the theme sets`() throws {
    let theme = DSTheme(colors: DSColorTheme(backgroundSecondary: .orange))
    let box = GroupBox { Block() } label: { Title() }.groupBoxStyle(.ds).dsTheme(theme)
    let tinted = GroupBox { Block() } label: { Title() }.groupBoxStyle(.ds(appearance: .tinted(Color.orange)))
    #expect(try pixels(of: box, in: .light) == pixels(of: tinted, in: .light))
  }

  @Test func `a group box style passes its card options on`() {
    let style = DSGroupBoxStyle.ds(.shadow, cornerStyle: .capsule, padding: 0, showsBorder: true)

    #expect(style.variant == .shadow)
    #expect(style.cornerStyle == .capsule)
    #expect(style.padding == 0)
    #expect(style.showsBorder)
    #expect(DSGroupBoxStyle.ds.variant == nil)
  }

  private struct Title: View {
    var body: some View {
      Rectangle().fill(.red).frame(width: 60, height: 10)
    }
  }

  private struct Block: View {
    var body: some View {
      Rectangle().fill(.blue).frame(width: 120, height: 30)
    }
  }

  private func pixels(of content: some View, in colorScheme: ColorScheme) throws -> Pixels {
    let renderer = ImageRenderer(content: content
      .frame(width: 240, height: 140)
      .background(.gray)
      .environment(\.colorScheme, colorScheme))
    return try Pixels(bytes: Array(#require(renderer.cgImage?.dataProvider?.data as Data?)))
  }
}
#endif
