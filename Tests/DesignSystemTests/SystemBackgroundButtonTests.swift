@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct SystemBackgroundButtonTests {
  nonisolated private static let theme = DSTheme(colors: DSColorTheme(accent: .orange, error: .indigo))

  #if os(tvOS)
  init() async throws {
    try await HostWindow(Color.clear).settle()
  }
  #endif

  @Test(arguments: [ColorScheme.light, .dark], [true, false])
  func `a secondary button looks like apple's bordered one`(colorScheme: ColorScheme, isEnabled: Bool) throws {
    let apple = try pixels(of: button().buttonStyle(.bordered).disabled(!isEnabled), in: colorScheme)
    let styled = button().buttonStyle(.dsSecondary).disabled(!isEnabled)

    #expect(try pixels(of: styled, in: colorScheme) == apple)
    #expect(try pixels(of: styled.tint(.purple), in: colorScheme) == apple)
  }

  @Test func `a secondary button keeps apple's background when the theme sets an accent`() throws {
    #if os(iOS)
    let apple = button(label: .orange).buttonStyle(.bordered)
    #else
    let apple = button().buttonStyle(.bordered)
    #endif
    #expect(try pixels(of: button().buttonStyle(.dsSecondary).dsTheme(Self.theme)) == pixels(of: apple))
  }

  @Test func `a secondary button that is unavailable looks like apple's in every theme`() throws {
    let apple = try pixels(of: button().buttonStyle(.bordered).disabled(true))
    #expect(try pixels(of: button().buttonStyle(.dsSecondary).disabled(true).dsTheme(Self.theme)) == apple)
  }

  #if !os(visionOS)
  @Test(arguments: [ColorScheme.light, .dark], [true, false])
  func `a destructive secondary button looks like apple's`(colorScheme: ColorScheme, isEnabled: Bool) throws {
    let apple = button(role: .destructive).buttonStyle(.bordered).disabled(!isEnabled)
    let styled = button(role: .destructive).buttonStyle(.dsSecondary).disabled(!isEnabled)
    #expect(try pixels(of: styled, in: colorScheme) == pixels(of: apple, in: colorScheme))
  }

  @Test func `a tint you pass fills a secondary button`() throws {
    let apple = try pixels(of: button().buttonStyle(.bordered).tint(.green))
    #expect(try pixels(of: button().buttonStyle(.dsSecondary(tint: .green)).dsTheme(Self.theme)) == apple)
    #expect(try pixels(of: button().buttonStyle(.dsSecondary)) != apple)
  }
  #endif

  #if os(tvOS)
  @Test(arguments: [ColorScheme.light, .dark], [true, false])
  func `a primary button looks like apple's until the theme sets an accent`(colorScheme: ColorScheme, isEnabled: Bool) throws {
    let apple = try pixels(of: button().buttonStyle(.borderedProminent).disabled(!isEnabled), in: colorScheme)
    let styled = button().buttonStyle(.dsPrimary).disabled(!isEnabled)

    #expect(try pixels(of: styled, in: colorScheme) == apple)
    #expect(try pixels(of: styled.dsTheme(Self.theme), in: colorScheme) != apple)
  }

  @Test func `a destructive primary button keeps apple's label on its soft red`() throws {
    let apple = button(role: .destructive).buttonStyle(.borderedProminent)
    let theme = DSTheme(colors: DSColorTheme(errorProminentLabel: .green))
    #expect(try pixels(of: button(role: .destructive).buttonStyle(.dsPrimary).dsTheme(theme)) == pixels(of: apple))
  }
  #endif

  #if os(iOS)
  @Test func `a destructive secondary button writes in the error color of the theme`() throws {
    let apple = button(role: .destructive, label: .indigo).buttonStyle(.bordered)
    let styled = button(role: .destructive).buttonStyle(.dsSecondary).dsTheme(Self.theme)
    #expect(try pixels(of: styled) == pixels(of: apple))
  }
  #endif

  @Test(arguments: [DSColorTheme.default, theme.colors])
  func `a glass button takes no color of its own`(colors: DSColorTheme) {
    #expect(DSTint.resolved(nil, role: nil, kind: .glass, in: colors) == nil)
    #expect(DSTint.label(of: nil, role: nil, kind: .glass, in: colors) == nil)
    #expect(DSTint.resolved(DSTint(.dsSuccess), role: nil, kind: .glass, in: colors)?.family == .success)
    #expect(DSTint.resolved(nil, role: nil, kind: .glassProminent, in: Self.theme.colors)?.family == .accent)
  }

  #if !os(visionOS)
  @Test func `a destructive glass button is red`() {
    let tint = DSTint.resolved(nil, role: .destructive, kind: .glass, in: Self.theme.colors)
    #if os(macOS)
    #expect(tint == nil)
    #expect(DSTint.label(of: nil, role: .destructive, kind: .glass, in: Self.theme.colors) == .dsError)
    #else
    #expect(tint?.family == .error)
    #endif
  }
  #endif

  #if !os(watchOS) && !os(visionOS)
  @Test func `a secondary menu looks like apple's bordered one`() async throws {
    let apple = try pixels(of: await image(of: menu.menuStyle(.button).buttonStyle(.bordered)))
    #expect(try pixels(of: await image(of: menu.menuStyle(.ds(.secondary)))) == apple)
    #if !os(iOS)
    #expect(try pixels(of: await image(of: menu.menuStyle(.ds(.secondary)).dsTheme(Self.theme))) == apple)
    #endif
  }

  private var menu: some View {
    Menu {
      Button {} label: { Text(verbatim: "Action") }
    } label: {
      Rectangle().frame(width: 40, height: 14)
    }
  }

  private func image(of content: some View) async throws -> CGImage {
    let content = content.frame(width: 200, height: 100).environment(\.colorScheme, .light)
    #if os(macOS)
    return try #require(ImageRenderer(content: content).cgImage)
    #else
    let window = HostWindow(content)
    try await window.settle()
    return try #require(window.pixels.flatMap(UIImage.init(data:))?.cgImage)
    #endif
  }

  private func pixels(of image: CGImage) throws -> Pixels {
    try Pixels(bytes: Array(#require(image.dataProvider?.data as Data?)))
  }
  #endif

  private func button(role: ButtonRole? = nil, label: Color? = nil) -> some View {
    Button(role: role) {} label: {
      if let label {
        Rectangle().foregroundStyle(label).frame(width: 40, height: 14)
      } else {
        Rectangle().frame(width: 40, height: 14)
      }
    }
  }

  private func pixels(of content: some View, in colorScheme: ColorScheme = .light) throws -> Pixels {
    try Rendering(content.background(colorScheme == .light ? .white : .black), width: 200, height: 100, colorScheme: colorScheme).pixels
  }
}
