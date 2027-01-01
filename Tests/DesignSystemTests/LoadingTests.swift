@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct LoadingTests {
  @Test func `the veil covers the corners until it takes a shape`() throws {
    let content = Color.clear
    let plain = try Rendering(content.dsLoading(true), width: 200, height: 200)
    let rounded = try Rendering(content.dsLoading(true, in: .rect(cornerRadius: 40)), width: 200, height: 200)

    #expect(plain.color(x: 0.01, y: 0.01)[3] > 0)
    #expect(rounded.color(x: 0.01, y: 0.01)[3] == 0)
    #expect(rounded.color(x: 0.01, y: 0.5) == plain.color(x: 0.01, y: 0.5))
  }

  @Test func `the veil of a screen goes under the bars, and a veil with a shape does not`() throws {
    let screen = Color.clear.dsLoading(true).safeAreaPadding(.vertical, 60)
    let shaped = Color.clear.dsLoading(true, in: Rectangle()).safeAreaPadding(.vertical, 60)
    let covered = try Rendering(screen, width: 200, height: 400)
    let uncovered = try Rendering(shaped, width: 200, height: 400)

    #expect(covered.color(x: 0.5, y: 0.01) == covered.color(x: 0.01, y: 0.5))
    #expect(covered.color(x: 0.5, y: 0.99) == covered.color(x: 0.01, y: 0.5))
    #expect(covered.color(x: 0.01, y: 0.5)[3] > 0)
    #expect(uncovered.color(x: 0.5, y: 0.01)[3] == 0)
  }

  @Test(arguments: [nil, "Loading"] as [LocalizedStringResource?])
  func `the card of the indicator leaves the content around it visible`(message: LocalizedStringResource?) throws {
    let loading = try Rendering(Color.clear.dsLoading(true, message: message), width: 400, height: 400)
    let veil = loading.color(x: 0.01, y: 0.01)

    #expect(loading.color(x: 0.05, y: 0.5) == veil)
    #expect(loading.color(x: 0.5, y: 0.05) == veil)
  }

  #if os(iOS) || os(tvOS)
  @Test func `the indicator keeps apple's gray until the theme sets an accent`() async throws {
    let theme = DSTheme(colors: DSColorTheme(accent: .orange))
    let apple = ProgressView().progressViewStyle(.circular)
    let row = DSLoadMoreRow(
      isLoading: true,
      hasFailed: false,
      loadingTitle: "Loading more…",
      retryButtonTitle: "Try again"
    ) {}
    let gray = try await indicatorColor(of: apple)
    let orange = try await indicatorColor(of: apple.tint(.orange))

    #expect(gray != orange)
    #expect(try await indicatorColor(of: row) == gray)
    #expect(try await indicatorColor(of: Color.clear.dsLoading(true)) == gray)
    #expect(try await indicatorColor(of: row.dsTheme(theme)) == orange)
    #expect(try await indicatorColor(of: Color.clear.dsLoading(true).dsTheme(theme)) == orange)
  }

  private func indicatorColor(of content: some View) async throws -> [CGFloat] {
    let window = HostWindow(content.environment(\.colorScheme, .light))
    try await window.settle()
    let indicator = try #require(window.descendant(UIActivityIndicatorView.self))
    let color = try #require(indicator.color).resolvedColor(with: indicator.traitCollection)
    return try #require(color.cgColor.converted(to: CGColorSpaceCreateDeviceRGB(), intent: .defaultIntent, options: nil)?.components)
  }
  #endif
}
