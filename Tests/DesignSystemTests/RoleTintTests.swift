#if os(macOS)
import AppKit
import DSUIKit
import SwiftUI
import Testing

/// The controls that turn a tint into an `NSColor` lose the environment, and `dsTheme` with it, when the tint is one of
/// the package's `Color` statics. The gauge is one of them. The switch and the progress view are too, but they draw
/// their tint only in the active window, and a test has none.
@MainActor
struct RoleTintTests {
  private static let theme = DSTheme(colors: DSColorTheme(
    groupedBackground: .brown,
    accent: .orange,
    secondaryAccent: .purple,
    errorLabel: .mint,
    inverseAccent: .pink
  ))

  @Test func `the accent tints with the theme's color`() throws {
    try expectTint(.orange) { $0.tint(.dsAccent) }
  }

  @Test func `another family tints with the theme's color`() throws {
    try expectTint(.purple) { $0.tint(.dsSecondaryAccent) }
  }

  @Test func `a piece of a family tints with the theme's color`() throws {
    try expectTint(.mint) { $0.tint(.dsError.label) }
  }

  @Test func `a grouped background tints with the theme's color`() throws {
    try expectTint(.brown) { $0.tint(.dsGroupedBackground) }
  }

  @Test func `an inverse role tints with the theme's color`() throws {
    try expectTint(.pink) { $0.tint(.dsInverseAccent) }
  }

  @Test func `a theme whose accent is another role tints with that role's color`() throws {
    let theme = DSTheme(colors: DSColorTheme(accent: .dsInfo, info: .orange))
    let gauge = Gauge(value: 1) { EmptyView() }
    let orange = try #require(pixels(of: gauge.tint(.orange)))

    #expect(pixels(of: gauge, theme: theme) == orange)
    #expect(pixels(of: gauge.dsTheme(.default), theme: theme) == orange)
  }

  private func expectTint(
    _ color: Color,
    tinted: (Gauge<EmptyView, EmptyView, EmptyView, EmptyView>) -> some View
  ) throws {
    let gauge = Gauge(value: 1) { EmptyView() }
    let role = try #require(pixels(of: tinted(gauge)))
    #expect(try role == #require(pixels(of: gauge.tint(color))))
    #expect(try role != #require(pixels(of: gauge.tint(.gray))))
  }

  private func pixels(of content: some View, theme: DSTheme = theme) -> Data? {
    let view = NSHostingView(rootView: content.frame(width: 100, height: 40).dsTheme(theme))
    view.frame = NSRect(x: 0, y: 0, width: 100, height: 40)
    let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = view
    view.layoutSubtreeIfNeeded()
    guard let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return nil }
    view.cacheDisplay(in: view.bounds, to: bitmap)
    return bitmap.tiffRepresentation
  }
}
#endif
