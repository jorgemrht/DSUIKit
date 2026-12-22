@testable import DSUIKit
import SwiftUI
import Testing

/// Without enough room, as on the watch or with the largest text size, a component must not draw its buttons over its
/// text. The tests measure frames, not pixels, so the font does not matter. What the watch draws in a layout of its own
/// is only covered on a watchOS simulator.
@MainActor
struct ButtonOverlapTests {
  /// The watch runs out of room with its default text size, the other platforms with the largest ones.
  private static var textSize: DynamicTypeSize {
    #if os(watchOS)
    .large
    #else
    .accessibility5
    #endif
  }

  /// The watch does not draw a button wider than its own screen, so the smallest one sets the limit.
  private static let fullWidth: CGFloat = 130
  nonisolated private static let screens = [CGSize(width: 162, height: 150), CGSize(width: 211, height: 190)]

  @Test(arguments: screens, [CGFloat(60), 400])
  func `the buttons of an app update come after its text`(screen: CGSize, textHeight: CGFloat) throws {
    let frames = try frames(in: screen) { log in
      DSAppUpdateLayout {
        Color.clear.frame(height: textHeight).logsFrame("text", in: log)
      } actions: {
        VStack {
          Button {} label: { Text(verbatim: "Update") }
          Button {} label: { Text(verbatim: "Not now") }
        }
        .buttonSizing(.flexible)
        .logsFrame("buttons", in: log)
      }
    }
    let text = try #require(frames["text"])
    let buttons = try #require(frames["buttons"])

    #expect(text.minY >= 0)
    #expect(text.height == textHeight)
    #expect(text.maxY <= buttons.minY)
    #if os(watchOS)
    #expect(buttons.width >= Self.fullWidth)
    #endif
  }

  @Test(arguments: screens, [CGFloat(20), 100, 1000])
  func `the close button of a banner does not cover its message`(screen: CGSize, messageWidth: CGFloat) throws {
    let frames = try frames(in: screen) { log in
      DSBannerLayout(isDismissible: true) {
        Color.clear
          .frame(idealWidth: messageWidth, maxWidth: messageWidth, minHeight: 20, idealHeight: 20, maxHeight: 20)
          .logsFrame("message", in: log)
      } dismissButton: {
        Button(role: .close) {}
          .buttonStyle(.dsGlassIcon)
          .logsFrame("button", in: log)
      }
    }
    let message = try #require(frames["message"])
    let button = try #require(frames["button"])

    #expect(!message.intersects(button))
    #expect(button.maxX <= screen.width)
    #if os(watchOS)
    #expect(message.width >= min(messageWidth, screen.width * 0.8))
    #expect(button.width >= .controlSizeS && button.height >= .controlSizeS)
    #endif
  }

  @Test(arguments: screens, [CGFloat(20), 400])
  func `the buttons of a welcome screen come after its features`(screen: CGSize, featureHeight: CGFloat) throws {
    let frames = try frames(in: screen) { log in
      DSWelcomeView(title: "Title") {
        Color.clear.frame(width: 20, height: 20).logsFrame("header", in: log)
      } features: {
        Color.clear.frame(height: featureHeight).logsFrame("features", in: log)
      } actions: {
        Button {} label: { Text(verbatim: "Not now") }.logsFrame("first button", in: log)
        Button {} label: { Text(verbatim: "Continue") }.logsFrame("last button", in: log)
      }
    }
    let header = try #require(frames["header"])
    let features = try #require(frames["features"])
    let first = try #require(frames["first button"])
    let last = try #require(frames["last button"])

    #expect(header.minY >= 0)
    #expect(header.maxY <= features.minY)
    #expect(features.height == featureHeight)
    #expect(features.maxY <= first.minY)
    #if os(watchOS)
    #expect(first.maxY <= last.minY)
    #expect(first.width >= Self.fullWidth && last.width >= Self.fullWidth)
    #endif
  }

  private func frames(in screen: CGSize, @ViewBuilder content: (FrameLog) -> some View) throws -> [String: CGRect] {
    let log = FrameLog()
    let renderer = ImageRenderer(content: content(log)
      .frame(width: screen.width, height: screen.height)
      .environment(\.dynamicTypeSize, Self.textSize))
    _ = try #require(renderer.cgImage)
    return log.frames
  }
}

private final class FrameLog {
  var frames: [String: CGRect] = [:]
}

private extension View {
  /// `onGeometryChange` does not run inside an `ImageRenderer`.
  func logsFrame(_ name: String, in log: FrameLog) -> some View {
    background {
      GeometryReader { proxy in
        let _ = log.frames[name] = proxy.frame(in: .global)
        Color.clear
      }
    }
  }
}
