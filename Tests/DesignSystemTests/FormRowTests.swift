#if os(iOS)
@testable import DSUIKit
import SwiftUI
import Testing
import UIKit

@MainActor
struct FormRowTests {
  private static let page = Color(red: 0, green: 0, blue: 1)
  private static let row = Color(red: 1, green: 0, blue: 0)
  private static let own = Color(red: 0, green: 1, blue: 0)
  private static let theme = DSTheme(colors: DSColorTheme(groupedBackground: page, groupedBackgroundSecondary: row))

  @Test func `the rows of a form take the color the theme gives to grouped content`() async throws {
    let color = try await rowColor(Form { Color.clear.frame(height: 60) }.formStyle(.ds).dsTheme(Self.theme))

    #expect(color == [255, 0, 0, 255])
  }

  @Test func `a row keeps its own background`() async throws {
    let form = Form { Color.clear.frame(height: 60).listRowBackground(Self.own) }.formStyle(.ds).dsTheme(Self.theme)

    #expect(try await rowColor(form) == [0, 255, 0, 255])
  }

  @Test func `the rows of a form are apple's until the theme sets a color`() async throws {
    let form = Form { Color.clear.frame(height: 60) }

    #expect(try await rowColor(form.formStyle(.ds)) == rowColor(form.formStyle(.grouped)))
  }

  private func rowColor(_ form: some View) async throws -> [Int] {
    let window = HostWindow(form.environment(\.colorScheme, .light), size: CGSize(width: 300, height: 300))
    try await window.settle()
    let image = try #require(window.pixels.flatMap(UIImage.init(data:)))
    return try Rendering(Image(uiImage: image).resizable(), width: 300, height: 300).color(x: 0.5, y: 0.2)
  }
}
#endif
