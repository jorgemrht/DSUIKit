@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct DividerTests {
  private static let theme = DSTheme(colors: DSColorTheme(separator: .orange))

  @Test(arguments: Axis.allCases, [ColorScheme.light, .dark])
  func `a divider is apple's until something colors it`(axis: Axis, colorScheme: ColorScheme) throws {
    let apple = try pixels(of: Divider(), across: axis, in: colorScheme)

    #expect(try pixels(of: DSDivider(), across: axis, in: colorScheme) == apple)
    #expect(try pixels(of: DSDivider().dsTheme(Self.theme), across: axis, in: colorScheme) != apple)
    #expect(try pixels(of: DSDivider(color: .red), across: axis, in: colorScheme) != apple)
  }

  @Test(arguments: Axis.allCases)
  func `a colored divider takes the space of apple's`(axis: Axis) throws {
    let apple = try size(of: Divider(), across: axis)

    #expect(try size(of: DSDivider(), across: axis) == apple)
    #expect(try size(of: DSDivider().dsTheme(Self.theme), across: axis) == apple)
    #expect(try size(of: DSDivider(color: .red), across: axis) == apple)
  }

  @Test(arguments: Axis.allCases, [ColorScheme.light, .dark])
  func `a divider draws only the color the theme or the caller sets`(axis: Axis, colorScheme: ColorScheme) throws {
    let size = try size(of: Divider(), across: axis)
    let color = Color.red.opacity(0.5)
    let theme = DSTheme(colors: DSColorTheme(separator: color))
    let expected = try pixels(of: color.frame(width: size.width, height: size.height), across: axis, in: colorScheme)

    #expect(try pixels(of: DSDivider(color: color), across: axis, in: colorScheme) == expected)
    #expect(try pixels(of: DSDivider().dsTheme(theme), across: axis, in: colorScheme) == expected)
    #expect(try pixels(of: DSDivider(color: color).dsTheme(Self.theme), across: axis, in: colorScheme) == expected)
  }

  @ViewBuilder
  private func stack(_ divider: some View, across axis: Axis) -> some View {
    let layout = axis == .vertical ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
    layout {
      Color.clear
      divider
      Color.clear
    }
    .frame(width: 40, height: 40)
  }

  private func pixels(of divider: some View, across axis: Axis, in colorScheme: ColorScheme) throws -> Data {
    let image = try image(of: stack(divider, across: axis)
      .background(colorScheme == .dark ? .black : .gray)
      .environment(\.colorScheme, colorScheme))
    return try #require(image.dataProvider?.data as Data?)
  }

  private func size(of divider: some View, across axis: Axis) throws -> CGSize {
    let log = FrameLog()
    _ = try image(of: stack(divider.logsFrame("divider", in: log), across: axis))
    return try #require(log.frames["divider"]).size
  }

  private func image(of content: some View) throws -> CGImage {
    let renderer = ImageRenderer(content: content)
    renderer.scale = 2
    return try #require(renderer.cgImage)
  }
}
