#if os(macOS)
@testable import DSUIKit
import SwiftUI
import Testing

/// The mask of a loading skeleton dims its content and never hides it, so no point of a black view may be clear. The
/// view needs a window: `ImageRenderer` does not run the animation of the shimmer.
@MainActor
struct SkeletonMaskTests {
  private static let small = CGSize(width: 100, height: 40)
  private static let large = CGSize(width: 400, height: 160)

  @Test func `a skeleton shows all its content when it is laid out again while it appears`() async throws {
    let window = window()
    try await expectAllContent(in: window, at: Self.large)
  }

  @Test func `a skeleton shows all its content when its size changes while it loads`() async throws {
    let window = window()
    for size in [Self.large, Self.small, Self.large] {
      try await Task.sleep(for: .milliseconds(200))
      try await expectAllContent(in: window, at: size)
    }
  }

  private func window() -> NSWindow {
    let window = NSWindow(
      contentRect: CGRect(origin: .zero, size: Self.small),
      styleMask: .borderless,
      backing: .buffered,
      defer: false
    )
    window.isReleasedWhenClosed = false
    window.contentView = NSHostingView(rootView: Color.black.dsSkeleton(true).environment(\.colorScheme, .light))
    window.contentView?.layoutSubtreeIfNeeded()
    return window
  }

  private func expectAllContent(in window: NSWindow, at size: CGSize) async throws {
    window.setContentSize(size)
    window.contentView?.layoutSubtreeIfNeeded()
    for _ in 0 ..< 5 {
      #expect(try lowestOpacity(in: window) > 0.3)
      try await Task.sleep(for: .milliseconds(20))
    }
  }

  private func lowestOpacity(in window: NSWindow) throws -> CGFloat {
    let host = try #require(window.contentView)
    let image = try #require(host.bitmapImageRepForCachingDisplay(in: host.bounds))
    host.cacheDisplay(in: host.bounds, to: image)
    let steps = 0 ... 10
    let opacities = steps.flatMap { column in
      steps.map { row in
        image.colorAt(x: column * (image.pixelsWide - 1) / 10, y: row * (image.pixelsHigh - 1) / 10)?.alphaComponent
      }
    }
    return try #require(opacities.map { $0 ?? 0 }.min())
  }
}
#endif
