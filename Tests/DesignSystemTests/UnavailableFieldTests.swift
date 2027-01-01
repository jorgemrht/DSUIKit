#if os(macOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct UnavailableFieldTests {
  private static let theme = DSTheme(colors: DSColorTheme(labelTertiary: .green))

  @Test(arguments: [ColorScheme.light, .dark])
  func `apple alone lightens the text of an unavailable field`(colorScheme: ColorScheme) async throws {
    let apple = try await textColor(of: field.textFieldStyle(.bordered).disabled(true), in: colorScheme)
    let area = DSTextArea(text: .constant("Typed"), prompt: "").disabled(true)

    #expect(try await textColor(of: field.dsTextField(.bordered).disabled(true), in: colorScheme) == apple)
    #expect(try await textColor(of: area, in: colorScheme) == apple)
  }

  @Test func `an unavailable field takes the color of the theme`() async throws {
    let apple = try await textColor(of: field.foregroundStyle(.green).textFieldStyle(.bordered).disabled(true))
    let styled = field.dsTextField(.bordered).disabled(true)

    #expect(try await textColor(of: styled.dsTheme(Self.theme)) == apple)
    #expect(try await textColor(of: styled) != apple)
  }

  private var field: some View {
    TextField(text: .constant("Typed")) { EmptyView() }
  }

  private func textColor(of content: some View, in colorScheme: ColorScheme = .light) async throws -> [Int] {
    let window = HostWindow(content.environment(\.colorScheme, colorScheme))
    try await window.settle()
    let field = try #require(window.descendant(NSTextField.self) { $0.stringValue == "Typed" })
    let attributed = field.attributedStringValue.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? NSColor
    var components: [Int] = []
    field.effectiveAppearance.performAsCurrentDrawingAppearance {
      if let color = (attributed ?? field.textColor)?.usingColorSpace(.sRGB) {
        components = [color.redComponent, color.greenComponent, color.blueComponent, color.alphaComponent]
          .map { Int(($0 * 255).rounded()) }
      }
    }
    try #require(!components.isEmpty)
    return components
  }
}
#endif
