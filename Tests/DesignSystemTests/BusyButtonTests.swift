@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct BusyButtonTests {
  @Test(arguments: DSButtonKind.allCases, [false, true])
  func `a busy button without a title keeps its size`(kind: DSButtonKind, isIconOnly: Bool) throws {
    let style = DSButtonStyle(kind: kind, isIconOnly: isIconOnly)
    let still = try size(of: button.buttonStyle(style).dsBusy(false))
    let busy = try size(of: button.buttonStyle(style).dsBusy(true))

    #expect(still.width > 0)
    #expect(busy == still)
  }

  @Test func `a button that is not busy looks like one without the modifier`() throws {
    #expect(try pixels(label(nil)) == pixels(label(DSBusy(isBusy: false, title: "Saving…"))))
  }

  @Test func `a busy label draws the indicator in the color of the text and hides the text`() throws {
    let isBusy = DSBusy(isBusy: true, title: nil)
    let busy = try pixels(label(isBusy, over: Rectangle().frame(width: 80, height: 20)))

    #expect(try busy == pixels(label(isBusy, over: Color.clear.frame(width: 80, height: 20))))
    #expect(try busy != pixels(Color.clear))
    #expect(busy.hasOnlyGreenOnWhite)
  }

  @Test func `a busy label shows the title it is given`() throws {
    let short = try size(of: label(DSBusy(isBusy: true, title: "Saving…")))
    let long = try size(of: label(DSBusy(isBusy: true, title: "Saving the changes…")))

    #expect(long.width > short.width)
  }

  @Test func `a busy icon button shows no title`() throws {
    let icon = button.buttonStyle(.dsIcon(hierarchy: .primary))

    #expect(try size(of: icon.dsBusy(true, title: "Saving the changes…")).width < 100)
  }

  @Test(arguments: [(false, true), (true, false)])
  func `a busy button looks disabled only inside a disabled view`(isDisabled: Bool, looksEnabled: Bool) throws {
    var isEnabled: Bool?
    _ = try size(of: Button {} label: { EnabledReader { isEnabled = $0 } }
      .buttonStyle(.dsPrimary)
      .dsBusy(true)
      .disabled(isDisabled))

    #expect(isEnabled == looksEnabled)
  }

  #if !os(watchOS)
  @Test func `a button does not show that it works until the work has lasted a moment`() async throws {
    let work = Work()
    let window = HostWindow(WorkView(work: work, delay: .seconds(600)))
    try await window.settle()

    work.isBusy = true
    try await window.settle()

    #expect(work.shown == DSBusy(isBusy: true, title: "Saving…", hasLasted: false))
    #expect(work.shown?.isShown == false)
  }

  @Test func `a button shows that it works once the work has lasted a moment`() async throws {
    let work = Work()
    let window = HostWindow(WorkView(work: work, delay: .zero))
    try await window.settle()

    work.isBusy = true
    for _ in 0 ..< 40 where work.shown?.isShown != true {
      try await window.settle()
    }

    #expect(work.shown?.isShown == true)
  }

  @Test func `a button that appears already working shows it at once, but not in its next work`() async throws {
    let work = Work()
    work.isBusy = true
    let window = HostWindow(WorkView(work: work, delay: .seconds(600)))
    try await window.settle()
    #expect(work.shown?.isShown == true)

    work.isBusy = false
    try await window.settle()
    work.isBusy = true
    try await window.settle()

    #expect(work.shown?.isBusy == true)
    #expect(work.shown?.isShown == false)
  }
  #endif

  @Test func `a busy label is still the label of the button until the work has lasted a moment`() throws {
    let busy = DSBusy(isBusy: true, title: "Saving…", hasLasted: false)

    #expect(try pixels(label(busy)) == pixels(label(nil)))
  }

  #if os(macOS)
  @Test(arguments: [(false, 1), (true, 0)], DSButtonKind.allCases)
  func `a busy button ignores the press`(scenario: (isBusy: Bool, presses: Int), kind: DSButtonKind) async throws {
    var presses = 0
    let window = HostWindow(Button("Save", systemSymbol: .testStar) { presses += 1 }
      .buttonStyle(DSButtonStyle(kind: kind))
      .keyboardShortcut("s")
      .dsBusy(scenario.isBusy))
    try await window.settle()
    let press = try #require(NSEvent.keyEvent(
      with: .keyDown,
      location: .zero,
      modifierFlags: .command,
      timestamp: 0,
      windowNumber: window.window.windowNumber,
      context: nil,
      characters: "s",
      charactersIgnoringModifiers: "s",
      isARepeat: false,
      keyCode: 1
    ))
    _ = window.window.performKeyEquivalent(with: press)
    try await window.settle()

    #expect(presses == scenario.presses)
  }

  @Test(
    arguments: [false, true],
    [(title: LocalizedStringResource?.none, value: ""), (title: "Saving…", value: "Saving…")]
  )
  func `VoiceOver finds the name of a busy button once, and its title as the value`(
    isIconOnly: Bool,
    scenario: (title: LocalizedStringResource?, value: String)
  ) async throws {
    let window = HostWindow(button
      .buttonStyle(DSButtonStyle(kind: .prominent, isIconOnly: isIconOnly))
      .dsBusy(true, title: scenario.title)
      .environment(\.accessibilityEnabled, true))
    try await window.settle()
    let element = try #require(window.accessibleElement(.button))

    #expect(element.value(forKey: "accessibilityLabel") as? String == "Save")
    #expect(element.value(forKey: "accessibilityValue") as? String ?? "" == scenario.value)
    #expect(element.value(forKey: "accessibilityEnabled") as? Bool == false)
  }
  #endif

  @Test func `a button without the modifier is not busy`() {
    #expect(EnvironmentValues().dsBusy == nil)
  }

  private var button: some View {
    Button("Save", systemSymbol: .testStar) {}
  }

  private func label(_ busy: DSBusy?, over content: some View = Text(verbatim: "Save changes")) -> some View {
    content
      .modifier(DSBusyLabel(busy: busy))
      .foregroundStyle(Color(red: 0, green: 1, blue: 0))
  }

  private func size(of content: some View) throws -> CGSize {
    let log = FrameLog()
    _ = try Rendering(content.fixedSize().logsFrame("content", in: log), width: 400, height: 200)
    return try #require(log.frames["content"]).size
  }

  private func pixels(_ content: some View) throws -> Pixels {
    try Rendering(content.frame(width: 200, height: 60).background(.white), width: 200, height: 60).pixels
  }
}

@MainActor
@Observable
private final class Work {
  var isBusy = false
  @ObservationIgnored var shown: DSBusy?
}

private struct WorkView: View {
  let work: Work
  let delay: Duration

  var body: some View {
    BusyReader { work.shown = $0 }
      .modifier(DSBusyModifier(isBusy: work.isBusy, title: "Saving…", delay: delay))
  }
}

private struct BusyReader: View {
  @Environment(\.dsBusy) private var busy

  let read: (DSBusy?) -> Void

  var body: some View {
    let _ = read(busy)
    Color.clear
  }
}

private struct EnabledReader: View {
  @Environment(\.isEnabled) private var isEnabled

  let read: (Bool) -> Void

  var body: some View {
    let _ = read(isEnabled)
    Color.clear.frame(width: 40, height: 14)
  }
}

private extension Pixels {
  var hasOnlyGreenOnWhite: Bool {
    stride(from: 0, to: bytes.count, by: 4).allSatisfy { bytes[$0 + 1] > 245 }
  }
}
