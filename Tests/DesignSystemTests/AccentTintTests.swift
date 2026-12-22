#if os(macOS)
import AppKit
@testable import DSUIKit
import SwiftUI
import Testing

/// Each tint is drawn in its own process, because one that asks for itself overflows the stack and ends it.
@MainActor
struct AccentTintTests {
  @Test func `the accent draws as the tint of a progress view`() async {
    await #expect(processExitsWith: .success) {
      await MainActor.run { _ = draw { ProgressView().tint(.dsAccent) } }
    }
  }

  @Test func `the secondary accent draws as the tint of a progress view`() async {
    await #expect(processExitsWith: .success) {
      await MainActor.run { _ = draw { ProgressView().tint(.dsSecondaryAccent) } }
    }
  }

  @Test func `the tertiary accent draws as the tint of a progress view`() async {
    await #expect(processExitsWith: .success) {
      await MainActor.run { _ = draw { ProgressView().tint(.dsTertiaryAccent) } }
    }
  }

  @Test func `a progress view draws inside a form`() async {
    await #expect(processExitsWith: .success) {
      await MainActor.run { _ = draw { Form { ProgressView() }.formStyle(.ds) } }
    }
  }

  @Test func `the accent draws as a tint in a theme that sets it`() async {
    await #expect(processExitsWith: .success) {
      await MainActor.run { _ = draw(colors: DSColorTheme(accent: .orange)) { ProgressView().tint(.dsAccent) } }
    }
  }

  @Test func `the accent draws as a tint in a theme that points at itself`() async {
    await #expect(processExitsWith: .success) {
      await MainActor.run { _ = draw(colors: DSColorTheme(accent: .dsAccent)) { ProgressView().tint(.dsAccent) } }
    }
  }

  @Test func `a theme whose accent is apple's accent color draws its tint`() async {
    await #expect(processExitsWith: .success) {
      await MainActor.run {
        _ = draw(colors: DSColorTheme(accent: .accentColor)) {
          VStack {
            ProgressView()
            Rectangle().fill(.tint)
          }
        }
      }
    }
  }

  @Test(arguments: ColorScheme.allCases)
  func `the default accent draws as apple's accent color`(scheme: ColorScheme) throws {
    let accent = try #require(draw { Rectangle().fill(.dsAccent).colorScheme(scheme) })
    let apple = try #require(draw { Rectangle().fill(Color.accentColor).colorScheme(scheme) })
    #expect(accent.colorAt(x: 100, y: 100) == apple.colorAt(x: 100, y: 100))
  }
}

@MainActor
private func draw(
  colors: DSColorTheme = .default,
  @ViewBuilder content: @MainActor () -> some View
) -> NSBitmapImageRep? {
  let view = NSHostingView(rootView: content().frame(width: 200, height: 200).dsTheme(DSTheme(colors: colors)))
  view.frame = NSRect(x: 0, y: 0, width: 200, height: 200)
  let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
  window.contentView = view
  view.layoutSubtreeIfNeeded()
  guard let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return nil }
  view.cacheDisplay(in: view.bounds, to: bitmap)
  return bitmap
}
#endif
