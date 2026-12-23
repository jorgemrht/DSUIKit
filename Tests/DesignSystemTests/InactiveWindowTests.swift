#if os(macOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct InactiveWindowTests {
  private static let theme = DSTheme(colors: DSColorTheme(
    accent: .orange,
    accentProminentLabel: .green,
    error: .purple,
    errorProminentLabel: .green
  ))

  @Test(arguments: [DSButtonKind.prominent, .glass, .glassProminent], [ButtonRole.destructive, nil])
  func `a button in an inactive window looks like apple's`(kind: DSButtonKind, role: ButtonRole?) async throws {
    for colorScheme in [ColorScheme.light, .dark] {
      for isIconOnly in [false, true] {
        let apple = kind.styled(button(role)).buttonBorderShape(isIconOnly ? .circle : .automatic)
        let styled = button(role).buttonStyle(DSButtonStyle(kind: kind, isIconOnly: isIconOnly))
        #expect(try await pixels(of: styled, in: colorScheme) == pixels(of: apple, in: colorScheme))
      }
    }
  }

  @Test func `a menu in an inactive window looks like apple's`() async throws {
    let menu = Menu {} label: { label }
    let apple = menu.menuStyle(.button).buttonStyle(.borderedProminent)
    #expect(try await pixels(of: menu.menuStyle(.ds(.primary))) == pixels(of: apple))
  }

  @Test(arguments: DSButtonKind.allCases)
  func `a label has its color only while the window is active`(kind: DSButtonKind) throws {
    let plain = Rectangle().foregroundStyle(.black)
    let colored = Rectangle().modifier(DSEnabledForeground(color: Color.green, kind: kind)).foregroundStyle(.black)

    #expect(try color(of: colored, isActive: true) == color(of: Rectangle().foregroundStyle(.green), isActive: true))
    #expect(try color(of: colored, isActive: false) == color(of: plain, isActive: false))
  }

  private var label: some View {
    Rectangle().frame(width: 40, height: 14)
  }

  private func button(_ role: ButtonRole?) -> some View {
    Button(role: role) {} label: { label }
  }

  private func color(of content: some View, isActive: Bool) throws -> [Int] {
    try Rendering(content.environment(\.appearsActive, isActive), width: 20, height: 20).color(x: 0.5, y: 0.5)
  }

  private func pixels(of content: some View, in colorScheme: ColorScheme = .light) async throws -> Data {
    let window = HostWindow(content
      .frame(width: 300, height: 300)
      .background(colorScheme == .light ? .white : .black)
      .dsTheme(Self.theme)
      .environment(\.appearsActive, false)
      .environment(\.colorScheme, colorScheme))
    try await window.settle()
    return try #require(window.pixels)
  }
}
#endif
