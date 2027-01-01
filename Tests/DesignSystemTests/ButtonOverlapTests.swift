@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct ButtonOverlapTests {
  private static var textSize: DynamicTypeSize {
    #if os(watchOS)
    .large
    #else
    .accessibility5
    #endif
  }

  private static let fullWidth: CGFloat = 130
  nonisolated private static let screens = [CGSize(width: 162, height: 150), CGSize(width: 211, height: 190)]
  #if os(tvOS)
  nonisolated private static let bannerScreens = [CGSize(width: 1920, height: 1080)]
  #elseif os(visionOS)
  nonisolated private static let bannerScreens = [CGSize(width: 390, height: 200)]
  #else
  nonisolated private static let bannerScreens = screens + [CGSize(width: 390, height: 200)]
  #endif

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
      } actionButton: {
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

  @Test(arguments: bannerScreens, [CGFloat(20), 180, 1000])
  func `the action of a banner goes under its message, and the close button covers neither`(
    screen: CGSize,
    messageWidth: CGFloat
  ) throws {
    for textSize in [DynamicTypeSize.large, Self.textSize] {
      let frames = try frames(in: screen, textSize: textSize) { log in
        DSBannerLayout(isDismissible: true, hasAction: true) {
          Color.clear
            .frame(idealWidth: messageWidth, maxWidth: messageWidth, minHeight: 20, idealHeight: 20, maxHeight: 20)
            .logsFrame("message", in: log)
        } actionButton: {
          Color.clear.frame(width: 80, height: 60).logsFrame("action", in: log)
        } dismissButton: {
          Button(role: .close) {}
            .buttonStyle(.dsGlassIcon)
            .logsFrame("close", in: log)
        }
      }
      let message = try #require(frames["message"])
      let action = try #require(frames["action"])
      let close = try #require(frames["close"])

      #expect(action.minY - message.maxY == 16)
      #expect(!message.intersects(close))
      #expect(!action.intersects(close))
      #expect(message.width > 0)
      #expect(close.maxX <= screen.width && action.minX >= 0)
    }
  }

  @Test(arguments: bannerScreens)
  func `the close button of a banner goes beside an action that leaves room for it`(screen: CGSize) throws {
    let frames = try bannerFrames(in: screen, actionWidth: 60)
    let message = try #require(frames["message"])
    let action = try #require(frames["action"])
    let close = try #require(frames["close"])

    #expect(close.minX >= action.maxX)
    #expect(abs(close.midY - action.midY) < 1)
    #expect(close.minY > message.maxY)
  }

  @Test(arguments: bannerScreens)
  func `the close button of a banner goes under an action as wide as the screen`(screen: CGSize) throws {
    let frames = try bannerFrames(in: screen, actionWidth: screen.width)
    let action = try #require(frames["action"])
    let close = try #require(frames["close"])

    #expect(close.minY >= action.maxY)
  }

  @Test(arguments: screens, [CGFloat(20), 400])
  func `the buttons of a message screen come after its content`(screen: CGSize, featureHeight: CGFloat) throws {
    let frames = try frames(in: screen) { log in
      DSMessageView(title: "Title") {
        Color.clear.frame(width: 20, height: 20).logsFrame("header", in: log)
      } content: {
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
    #expect(first.maxY <= last.minY)
    #if os(watchOS)
    #expect(first.width >= Self.fullWidth && last.width >= Self.fullWidth)
    #endif
  }

  private func bannerFrames(in screen: CGSize, actionWidth: CGFloat) throws -> [String: CGRect] {
    try frames(in: screen) { log in
      DSBannerLayout(isDismissible: true, hasAction: true) {
        Color.clear
          .frame(idealWidth: 3000, maxWidth: 3000, minHeight: 20, idealHeight: 20, maxHeight: 20)
          .logsFrame("message", in: log)
      } actionButton: {
        Color.clear.frame(width: actionWidth, height: 60).logsFrame("action", in: log)
      } dismissButton: {
        Button(role: .close) {}
          .buttonStyle(.dsGlassIcon)
          .logsFrame("close", in: log)
      }
    }
  }

  private func frames(
    in screen: CGSize,
    textSize: DynamicTypeSize = textSize,
    @ViewBuilder content: (FrameLog) -> some View
  ) throws -> [String: CGRect] {
    let log = FrameLog()
    let renderer = ImageRenderer(content: content(log)
      .frame(width: screen.width, height: screen.height)
      .environment(\.dynamicTypeSize, textSize))
    _ = try #require(renderer.cgImage)
    return log.frames
  }
}
