@testable import DSUIKit
import SwiftUI
import Testing

/// A view keeps its state only while its identity does not change, and an `if` around it changes it. These tests switch
/// what can change while an app runs and check that the views below are still the same ones.
@MainActor
struct ViewStateTests {
  private static let accent = DSTheme(colors: DSColorTheme(accent: .orange))

  @Test func `switching to a theme with an accent keeps the state`() throws {
    try expectOneIdentity([.default, Self.accent, .default]) { theme, log in
      IdentityProbe(log: log).dsTheme(theme)
    }
  }

  @Test func `changing the corners of a field keeps its state`() throws {
    try expectOneIdentity([nil, DSCornerStyle.capsule, .fixed(4), nil]) { style, log in
      IdentityProbe(log: log).dsTextField(.bordered).dsCornerStyle(style)
    }
  }

  @Test func `the end of loading keeps the state of a skeleton`() throws {
    try expectOneIdentity([true, false, true]) { isLoading, log in
      IdentityProbe(log: log).dsSkeleton(isLoading)
    }
  }

  #if !os(watchOS)
  @Test func `disabling a menu keeps its state`() throws {
    let theme = DSTheme(colors: DSColorTheme(accentProminentLabel: .black))
    try expectOneIdentity([(theme, true), (theme, false), (.default, true)]) { value, log in
      IdentityProbe(log: log)
        .dsMenu(.primary)
        .disabled(!value.1)
        .dsTheme(value.0)
    }
  }
  #endif

  @Test func `a theme without an accent keeps the tint around it`() throws {
    let tinted = try pixels(of: TintSample().tint(.purple))
    let untinted = try pixels(of: TintSample())

    #expect(tinted != untinted)
    #expect(try pixels(of: TintSample().dsTheme(.default)) == untinted)
    #expect(try pixels(of: TintSample().dsTheme(.default).tint(.purple)) == tinted)
    #expect(try pixels(of: TintSample().dsTheme(Self.accent).tint(.purple)) == pixels(of: TintSample().tint(.orange)))
  }

  @Test func `a nested theme without an accent keeps the tint of the outer one`() throws {
    #expect(try pixels(of: TintSample().dsTheme(.default).dsTheme(Self.accent))
      == pixels(of: TintSample().tint(.orange)))
    #expect(try pixels(of: TintSample().dsTheme(.default).tint(.purple).dsTheme(Self.accent))
      == pixels(of: TintSample().tint(.purple)))
    #expect(try pixels(of: TintSample().dsTheme(Self.accent).dsTheme(.default).tint(.purple))
      == pixels(of: TintSample().tint(.orange)))
  }

  @Test func `the tint around a theme comes back when the accent goes`() throws {
    let renderer = ImageRenderer(content: sized(TintSample().dsTheme(Self.accent).tint(.purple)))
    let orange = try data(of: renderer)
    renderer.content = sized(TintSample().dsTheme(.default).tint(.purple))
    let purple = try data(of: renderer)
    renderer.content = sized(TintSample().dsTheme(.default).tint(.green))
    let green = try data(of: renderer)

    #expect(try orange == pixels(of: TintSample().tint(.orange)))
    #expect(try purple == pixels(of: TintSample().tint(.purple)))
    #expect(try green == pixels(of: TintSample().tint(.green)))
  }

  private struct TintSample: View {
    var body: some View {
      HStack(spacing: 0) {
        Rectangle().fill(.tint)
        Rectangle().fill(.tint.secondary)
        Rectangle().fill(Color.accentColor)
      }
    }
  }

  private func expectOneIdentity<Value>(
    _ values: [Value],
    @ViewBuilder content: (Value, IdentityLog) -> some View
  ) throws {
    let log = IdentityLog()
    let renderer = try ImageRenderer(content: content(#require(values.first), log))
    for value in values {
      renderer.content = content(value, log)
      _ = renderer.cgImage
    }
    #expect(log.identities.count == 1)
  }

  private func sized(_ content: some View) -> some View {
    content.frame(width: 90, height: 20).environment(\.colorScheme, .light)
  }

  private func pixels(of content: some View) throws -> Data {
    try data(of: ImageRenderer(content: sized(content)))
  }

  private func data(of renderer: ImageRenderer<some View>) throws -> Data {
    try #require(renderer.cgImage?.dataProvider?.data as Data?)
  }
}

private final class IdentityLog {
  var identities: Set<UUID> = []
}

private struct IdentityProbe: View {
  @State private var identity = UUID()

  let log: IdentityLog

  var body: some View {
    let _ = log.identities.insert(identity)
    Color.clear.frame(width: 10, height: 10)
  }
}

#if os(macOS) || os(iOS) || os(visionOS)
/// `ImageRenderer` does not draw a form, so these run in a window.
@MainActor
struct FormStateTests {
  enum ThemeCase: CaseIterable {
    case accent
    case groupedBackground
    case both

    var theme: DSTheme {
      switch self {
      case .accent: DSTheme(colors: DSColorTheme(accent: .orange))
      case .groupedBackground: DSTheme(colors: DSColorTheme(groupedBackground: .orange))
      case .both: DSTheme(colors: DSColorTheme(groupedBackground: .orange, accent: .orange))
      }
    }
  }

  @Test(arguments: ThemeCase.allCases)
  func `switching the theme keeps the state of a form`(themeCase: ThemeCase) async throws {
    let log = IdentityLog()
    let window = HostWindow(form(log).dsTheme(.default))
    try await window.settle()
    for theme in [themeCase.theme, .default] {
      window.show(form(log).dsTheme(theme))
      try await window.settle()
    }
    #expect(log.identities.count == 1)
  }

  @Test func `a form keeps apple's background until the theme sets one`() async throws {
    let sample = Form { Color.red.frame(width: 20, height: 20) }
    let apple = try await pixels(of: sample.formStyle(.grouped))
    let hidden = try await pixels(of: sample.formStyle(.grouped).scrollContentBackground(.hidden))

    #if !os(visionOS)
    // On visionOS Apple's form has no background of its own.
    #expect(apple != hidden)
    #endif
    #expect(try await pixels(of: sample.formStyle(.ds)) == apple)
    #expect(try await pixels(of: sample.formStyle(.ds).scrollContentBackground(.hidden)) == hidden)
    #expect(try await pixels(of: sample.formStyle(.ds).dsTheme(ThemeCase.groupedBackground.theme))
      == pixels(of: sample.formStyle(.grouped).scrollContentBackground(.hidden).background(.orange)))
  }

  @Test func `a form leaves the tint of its controls to the theme and the app`() async throws {
    let sample = Form { Rectangle().fill(.tint).frame(width: 100, height: 20) }
    let purple = try await pixels(of: sample.formStyle(.grouped).tint(.purple))

    #expect(try await pixels(of: sample.formStyle(.grouped)) != purple)
    #expect(try await pixels(of: sample.formStyle(.ds).tint(.purple)) == purple)
    #expect(try await pixels(of: sample.formStyle(.ds).dsTheme(ThemeCase.accent.theme))
      == pixels(of: sample.formStyle(.grouped).tint(.orange)))
  }

  #if os(iOS)
  @Test func `a switch keeps apple's color, in a form and out of it, until something tints it`() async throws {
    let toggle = Toggle(isOn: .constant(true)) { EmptyView() }

    #expect(try await switchTint(of: toggle.toggleStyle(.dsSwitch)) == nil)
    #expect(try await switchTint(of: Form { toggle.toggleStyle(.dsSwitch) }.formStyle(.ds)) == nil)
    #expect(try await switchTint(of: toggle.toggleStyle(.dsSwitch).dsTheme(ThemeCase.accent.theme)) != nil)
    #expect(try await switchTint(of: toggle.toggleStyle(.dsSwitch(tint: .purple))) != nil)
  }

  private func switchTint(of content: some View) async throws -> UIColor? {
    let window = HostWindow(content)
    try await window.settle()
    return try #require(window.descendant(UISwitch.self)).onTintColor
  }
  #endif

  #if os(macOS)
  /// One theme at a time: SwiftUI has a single focus, so another window would take it.
  @Test(.serialized, arguments: ThemeCase.allCases)
  func `switching the theme keeps the text being typed, its focus and the scroll position`(themeCase: ThemeCase) async throws {
    let window = HostWindow(TypingForm().dsTheme(.default))
    try await window.settle()
    let field = try #require(window.descendant(NSTextField.self) { $0.isEditable })
    let scroll = try #require(window.descendant(NSScrollView.self) { _ in true })
    #expect(window.window.makeFirstResponder(field))
    try #require(field.currentEditor() as? NSTextView).insertText("typed", replacementRange: NSRange(0 ..< 0))
    scroll.contentView.scroll(to: NSPoint(x: 0, y: scroll.contentView.bounds.minY + 12))
    try await window.settle()
    let position = scroll.contentView.bounds.origin
    try #require(field.currentEditor() != nil)

    for theme in [themeCase.theme, .default] {
      window.show(TypingForm().dsTheme(theme))
      try await window.settle()
      #expect(window.descendant(NSTextField.self) { $0.isEditable } === field)
      #expect(field.stringValue == "typed")
      #expect(field.currentEditor() != nil && field.currentEditor() === window.window.firstResponder)
      #expect(window.descendant(NSScrollView.self) { _ in true } === scroll)
      #expect(scroll.contentView.bounds.origin == position)
    }
  }

  private struct TypingForm: View {
    @State private var text = ""

    var body: some View {
      Form {
        TextField(text: $text) { Text(verbatim: "Name") }
          .dsTextField(.bordered)
        ForEach(0 ..< 20, id: \.self) { _ in
          Color.red.frame(height: 30)
        }
      }
      .formStyle(.ds)
    }
  }
  #endif

  private func form(_ log: IdentityLog) -> some View {
    Form { IdentityProbe(log: log) }.formStyle(.ds)
  }

  private func pixels(of content: some View) async throws -> Data {
    let window = HostWindow(content.environment(\.colorScheme, .light))
    try await window.settle()
    return try #require(window.pixels)
  }
}

@MainActor
private final class HostWindow {
  private static let bounds = CGRect(x: 0, y: 0, width: 300, height: 300)

  #if os(macOS)
  let window = NSWindow(contentRect: bounds, styleMask: .borderless, backing: .buffered, defer: false)
  private let host: NSHostingView<AnyView>

  init(_ content: some View) {
    host = NSHostingView(rootView: AnyView(content))
    window.isReleasedWhenClosed = false
    window.contentView = host
  }

  var pixels: Data? {
    guard let image = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return nil }
    host.cacheDisplay(in: host.bounds, to: image)
    return image.tiffRepresentation
  }

  func descendant<View: NSView>(_: View.Type, where isMatch: (View) -> Bool) -> View? {
    var pending: [NSView] = [host]
    while let view = pending.popLast() {
      if let match = view as? View, isMatch(match) { return match }
      pending.append(contentsOf: view.subviews.reversed())
    }
    return nil
  }
  #else
  private let window = UIWindow(frame: bounds)
  private let host: UIHostingController<AnyView>

  init(_ content: some View) {
    host = UIHostingController(rootView: AnyView(content))
    window.rootViewController = host
    window.isHidden = false
  }

  var pixels: Data? {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(bounds: Self.bounds, format: format).image { context in
      host.view.layer.render(in: context.cgContext)
    }
    .pngData()
  }

  func descendant<View: UIView>(_: View.Type) -> View? {
    var pending: [UIView] = [host.view]
    while let view = pending.popLast() {
      if let match = view as? View { return match }
      pending.append(contentsOf: view.subviews.reversed())
    }
    return nil
  }
  #endif

  /// The type of the root view stays the same, so only what the content does can change an identity.
  func show(_ content: some View) {
    host.rootView = AnyView(content)
  }

  func settle() async throws {
    #if os(macOS)
    host.layoutSubtreeIfNeeded()
    #else
    host.view.setNeedsLayout()
    host.view.layoutIfNeeded()
    #endif
    try await Task.sleep(for: .milliseconds(50))
  }
}
#endif
