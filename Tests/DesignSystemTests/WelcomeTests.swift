#if !os(watchOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct WelcomeTests {
  @Test func `the button of the welcome runs its action`() async throws {
    let log = ActionLog()
    let window = try await show(welcome { log.actions.append("main") }, size: CGSize(width: 1000, height: 900))

    #expect(window.press("Continue"))
    #expect(log.actions == ["main"])
  }

  #if os(macOS) || os(tvOS) || os(visionOS)
  @Test func `with room for two columns the card goes beside the introduction and centered`() async throws {
    let log = FrameLog()
    _ = try await show(splitWelcome {
      Color.clear.frame(height: 100).logsFrame("content", in: log)
    }, size: CGSize(width: 1760, height: 960))
    let content = try #require(log.frames["content"])

    #expect(content.minX > 880)
    #expect(content.minY > 300)
    #expect(content.maxY < 700)
  }
  #endif

  #if os(macOS) || os(visionOS)
  @Test func `a narrow window puts the card under the introduction and keeps the state of its content`() async throws {
    let log = FrameLog()
    let resizer = WidthSwitcher()
    let window = try await show(
      ResizableSplitWelcome(resizer: resizer, log: log),
      size: CGSize(width: 1200, height: 900)
    )
    let wide = try #require(log.frames["content"])
    resizer.width = 600
    try await window.settle()
    try await window.settle()
    let narrow = try #require(log.frames["content"])

    #expect(wide.minX > 600)
    #expect(narrow.width < 600)
    #expect(narrow.minY > wide.minY)
    #expect(resizer.contentAppearances == 1)
  }
  #endif

  #if os(macOS)
  @Test func `a sheet of the Mac has room for the two columns`() async throws {
    let window = HostWindow(
      Color.clear.sheet(isPresented: .constant(true)) { splitWelcome { Color.clear.frame(height: 100) } },
      size: CGSize(width: 1300, height: 860)
    )
    window.window.setFrameOrigin(CGPoint(x: -5000, y: 0))
    window.window.orderFrontRegardless()
    defer { window.window.orderOut(nil) }
    try await window.settle()
    let sheet = try #require(window.window.attachedSheet)
    defer { window.window.endSheet(sheet) }

    #expect(sheet.contentView?.bounds.size == CGSize(width: 1120, height: 640))
  }
  #endif

  private func welcome(action: @escaping @MainActor () -> Void) -> some View {
    DSWelcomeView(
      icon: Image(systemSymbol: DSSystemSymbol("app.fill")),
      title: "Welcome",
      features: [
        DSFeatureRow(title: "Share", subtitle: "Send a link", systemSymbol: DSSystemSymbol("link")),
        DSFeatureRow(title: "Search", subtitle: "Find anything", systemSymbol: DSSystemSymbol("magnifyingglass"))
      ],
      buttonTitle: "Continue",
      action: action
    )
  }

  private func show(_ content: some View, size: CGSize) async throws -> HostWindow {
    let window = HostWindow(content.environment(\.accessibilityEnabled, true), size: size)
    try await window.settle()
    try await window.settle()
    return window
  }
}

#if os(macOS) || os(tvOS) || os(visionOS)
@MainActor
private func splitWelcome(@ViewBuilder content: () -> some View) -> some View {
  DSWelcomeSplitView(
    icon: Image(systemSymbol: DSSystemSymbol("app.fill")),
    title: "Welcome",
    subtitle: "All in one place",
    highlights: [
      Label("Live", systemSymbol: DSSystemSymbol("bolt")),
      Label("Alerts", systemSymbol: DSSystemSymbol("bell"))
    ],
    cardTitle: "First step",
    cardSubtitle: "Connect one",
    buttonTitle: "Continue",
    action: {},
    content: content
  )
}
#endif

#if os(macOS) || os(visionOS)
@MainActor
@Observable
private final class WidthSwitcher {
  var width: CGFloat = 1200
  @ObservationIgnored var contentAppearances = 0
}

private struct ResizableSplitWelcome: View {
  let resizer: WidthSwitcher
  let log: FrameLog

  var body: some View {
    splitWelcome {
      Color.clear
        .frame(height: 100)
        .logsFrame("content", in: log)
        .onAppear { resizer.contentAppearances += 1 }
    }
    .frame(width: resizer.width, height: 900)
  }
}
#endif
#endif
