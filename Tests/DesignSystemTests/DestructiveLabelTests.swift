#if !os(visionOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct DestructiveLabelTests {
  private static let theme = DSTheme(colors: DSColorTheme(error: .blue))
  private static let styles = [DSButtonStyle.dsTertiary, .dsIcon]
  private static let tinted = [DSButtonStyle.dsTertiary(tint: .dsSuccess), .dsIcon(tint: .dsSuccess)]

  @Test func `a destructive button without a border takes the error color of the theme`() async throws {
    for style in Self.styles {
      let color = try await color(of: button.buttonStyle(style).dsTheme(Self.theme))
      #expect(color[2] > color[0] + 60)
    }
  }

  @Test func `a destructive button without a border takes the tint you pass`() async throws {
    for style in Self.tinted {
      let color = try await color(of: button.buttonStyle(style))
      #expect(color[1] > color[0] + 60)
    }
  }

  #if !os(macOS)
  @Test func `a destructive button without a border keeps apple's red by default and apple's gray when disabled`() async throws {
    let apple = button.buttonStyle(.borderless)
    #expect(try await color(of: button.buttonStyle(.dsTertiary)) == color(of: apple))
    for style in [DSButtonStyle.dsTertiary, .dsTertiary(tint: .dsSuccess)] {
      #expect(try await color(of: button.buttonStyle(style).dsTheme(Self.theme).disabled(true)) == color(of: apple.disabled(true)))
    }
  }
  #endif

  private var button: some View {
    Button(role: .destructive) {} label: { Rectangle().frame(width: 60, height: 40) }
  }

  private func color(of content: some View) async throws -> [Int] {
    #if os(macOS)
    let window = HostWindow(content.frame(width: 300, height: 300).background(.white))
    try await window.settle()
    let image = try #require(window.pixels.flatMap(NSBitmapImageRep.init(data:)))
    let color = try #require(image.colorAt(x: image.pixelsWide / 2, y: image.pixelsHigh / 2))
    return [color.redComponent, color.greenComponent, color.blueComponent].map { Int($0 * 255) }
    #else
    return try Rendering(content.background(.white), width: 200, height: 100).color(x: 0.5, y: 0.5)
    #endif
  }
}
#endif
