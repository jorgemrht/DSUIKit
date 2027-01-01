#if !os(watchOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct ProgressViewStyleTests {
  private static let theme = DSTheme(colors: DSColorTheme(accent: .orange))

  #if os(macOS)
  @Test(arguments: [ColorScheme.light, .dark], [ColorSchemeContrast.standard, .increased])
  func `a bar keeps its color in an inactive window`(scheme: ColorScheme, contrast: ColorSchemeContrast) async throws {
    func pixels(tint: Color) async throws -> Data {
      let window = HostWindow(progress(0.5)
        .progressViewStyle(.dsLinear(tint: tint))
        .environment(\.colorScheme, scheme)
        .environment(\._colorSchemeContrast, contrast))
      try await window.settle()
      #expect(!window.window.isKeyWindow)
      return try #require(window.pixels)
    }

    #expect(try await pixels(tint: .green) != pixels(tint: .red))
  }

  @Test func `a bar takes its color from its tint, the tint around it and the theme, in that order`() throws {
    let bar = progress(0.5).progressViewStyle(.dsLinear)

    #expect(try start(of: bar.tint(.purple)) == color(.purple))
    #expect(try start(of: bar.dsTheme(Self.theme)) == color(.orange))
    #expect(try start(of: bar.tint(.purple).dsTheme(Self.theme)) == color(.purple))
    #expect(try start(of: progress(0.5).progressViewStyle(.dsLinear(tint: .green)).tint(.purple)) == color(.green))
  }

  @Test(arguments: [
    (0, 0.1, false), (0.5, 0.45, true), (0.5, 0.55, false), (1, 0.95, true), (-1, 0.1, false), (2, 0.95, true),
    (.nan, 0.1, false)
  ])
  func `a bar fills its fraction from the leading edge`(fraction: Double, x: Double, isFilled: Bool) throws {
    let bar = DSProgressBar(fraction: fraction, tint: AnyShapeStyle(.green))
    let mirrored = bar.environment(\.layoutDirection, .rightToLeft)

    #expect(try (Rendering(bar, width: 100, height: 20).color(x: x, y: 0.5) == color(.green)) == isFilled)
    #expect(try (Rendering(mirrored, width: 100, height: 20).color(x: 1 - x, y: 0.5) == color(.green)) == isFilled)
  }

  @Test(arguments: [ControlSize.mini, .small, .regular, .large, .extraLarge], [true, false])
  func `a bar takes the space of apple's`(controlSize: ControlSize, hidesLabels: Bool) {
    let progress = ProgressView(value: 0.5) { Text(verbatim: "Label") } currentValueLabel: { Text(verbatim: "50 %") }
    let visibility = hidesLabels ? Visibility.hidden : .automatic
    let apple = progress.progressViewStyle(.linear).controlSize(controlSize).labelsVisibility(visibility)
    let bar = progress.progressViewStyle(.dsLinear).controlSize(controlSize).labelsVisibility(visibility)

    #expect(size(of: bar) == size(of: apple))
  }

  @Test func `a progress with no known amount is apple's`() async throws {
    let window = HostWindow(ProgressView().progressViewStyle(.dsLinear))
    try await window.settle()

    #expect(window.descendant(NSProgressIndicator.self) { $0.isIndeterminate } != nil)
  }

  private func size(of content: some View) -> CGSize {
    NSHostingView(rootView: content.frame(width: 100)).fittingSize
  }

  private func start(of content: some View) throws -> [Int] {
    try Rendering(content, width: 100, height: 20).color(x: 0.25, y: 0.5)
  }

  private func color(_ color: Color) throws -> [Int] {
    try Rendering(color, width: 10, height: 10).color(x: 0.5, y: 0.5)
  }
  #else
  @Test func `a bar is apple's`() async throws {
    let apple = try await pixels(of: progress(0.5).progressViewStyle(.linear))
    let purple = try await pixels(of: progress(0.5).progressViewStyle(.linear).tint(.purple))

    #expect(apple != purple)
    #expect(try await pixels(of: progress(0.5).progressViewStyle(.dsLinear)) == apple)
    #expect(try await pixels(of: progress(0.5).progressViewStyle(.dsLinear).tint(.purple)) == purple)
    #expect(try await pixels(of: progress(0.5).progressViewStyle(.dsLinear(tint: .purple))) == purple)
  }

  private func pixels(of content: some View) async throws -> Data {
    let window = HostWindow(content.frame(width: 200).environment(\.colorScheme, .light))
    try await window.settle()
    return try #require(window.pixels)
  }
  #endif

  private func progress(_ value: Double) -> some View {
    ProgressView(value: value)
  }
}
#endif
