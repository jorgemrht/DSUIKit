@testable import DSUIKit
import SwiftUI
import Testing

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

  @Test func `disabling a field or changing the theme keeps its state`() throws {
    let theme = DSTheme(colors: DSColorTheme(labelTertiary: .green))
    try expectOneIdentity([(DSTheme.default, true), (.default, false), (theme, false)]) { value, log in
      IdentityProbe(log: log).dsTextField(.bordered).disabled(!value.1).dsTheme(value.0)
    }
  }

  @Test func `changing the variant or the theme of a card keeps its state`() throws {
    let grouped = DSTheme(colors: DSColorTheme(groupedBackgroundSecondary: .purple))
    let values: [(DSCardVariant, DSTheme)] = [(.background, .default), (.shadow, grouped), (.bordered, .default)]
    try expectOneIdentity(values) { value, log in
      IdentityProbe(log: log).dsCard(value.0).dsTheme(value.1)
    }
  }

  #if !os(tvOS) && !os(watchOS)
  @Test func `changing the variant or the theme of a group box keeps its state`() throws {
    let grouped = DSTheme(colors: DSColorTheme(groupedBackgroundSecondary: .purple))
    let values: [(DSCardVariant, DSTheme)] = [(.background, .default), (.shadow, grouped), (.bordered, .default)]
    try expectOneIdentity(values) { value, log in
      GroupBox { IdentityProbe(log: log) }.groupBoxStyle(.ds(value.0)).dsTheme(value.1)
    }
  }
  #endif

  @Test func `the end of loading keeps the state of a skeleton`() throws {
    try expectOneIdentity([true, false, true]) { isLoading, log in
      IdentityProbe(log: log).dsSkeleton(isLoading)
    }
  }

  @Test func `disabling a control or changing the color of its label keeps its state`() throws {
    try expectOneIdentity([(Color.black, true), (.black, false), (nil, true)]) { value, log in
      IdentityProbe(log: log)
        .modifier(DSEnabledForeground(color: value.0, kind: .prominent))
        .disabled(!value.1)
    }
  }

  #if os(macOS)
  @Test func `a window that becomes inactive and active again keeps the state of a button`() throws {
    let theme = DSTheme(colors: DSColorTheme(errorProminentLabel: .black))
    for style in [DSButtonStyle.dsPrimary, .dsGlass, .dsGlassProminent, .dsIcon(hierarchy: .primary)] {
      try expectOneIdentity([true, false, true]) { isActive, log in
        Button(role: .destructive) {} label: { IdentityProbe(log: log) }
          .buttonStyle(style)
          .labelStyle(.titleAndIcon)
          .dsTheme(theme)
          .environment(\.appearsActive, isActive)
      }
    }
  }
  #endif

  @Test func `an error that appears keeps the state of the field and of its texts`() throws {
    let error = DSValidationResult.invalid("Wrong")
    try expectOneIdentity([DSTextFieldState.normal, .error, .normal]) { state, log in
      IdentityProbe(log: log).dsTextField(title: "Title", state: state)
    }
    try expectOneIdentity([DSTextFieldState.normal, .error, .normal]) { state, log in
      IdentityProbe(log: log).modifier(DSErrorSymbol(isShown: state == .error, color: DSAppearanceColor(.dsError)))
    }
    try expectOneIdentity([DSValidationResult?.none, error, .valid]) { result, log in
      IdentityProbe(log: log).dsFieldMessage(result)
    }
    try expectOneIdentity([DSValidationResult?.none, error, .valid]) { result, log in
      IdentityProbe(log: log).dsTextField(title: "Title").dsFieldContext(result: result, focus: .local)
    }
  }

  @Test(arguments: [ButtonRole.destructive, nil])
  func `disabling a button without a border or changing its theme keeps its state`(role: ButtonRole?) throws {
    let theme = DSTheme(colors: DSColorTheme(label: .green, accent: .orange, error: .blue))
    for style in [DSButtonStyle.dsTertiary, .dsIcon] {
      try expectOneIdentity([(theme, true), (theme, false), (.default, true)]) { value, log in
        Button(role: role) {} label: { IdentityProbe(log: log) }
          .buttonStyle(style)
          .disabled(!value.1)
          .dsTheme(value.0)
      }
    }
  }

  @Test(arguments: [ButtonRole.destructive, nil])
  func `disabling a secondary or glass button or changing its theme keeps its state`(role: ButtonRole?) throws {
    let theme = DSTheme(colors: DSColorTheme(accent: .orange, error: .blue))
    for style in [DSButtonStyle.dsSecondary, .dsIcon(hierarchy: .secondary), .dsGlass, .dsGlassIcon] {
      try expectOneIdentity([(theme, true), (theme, false), (.default, true)]) { value, log in
        Button(role: role) {} label: { IdentityProbe(log: log) }
          .buttonStyle(style)
          .labelStyle(.titleAndIcon)
          .disabled(!value.1)
          .dsTheme(value.0)
      }
    }
  }

  @Test func `the prominent label of a theme keeps the state of a button`() throws {
    let theme = DSTheme(colors: DSColorTheme(accentProminentLabel: .white))
    for style in [DSButtonStyle.dsPrimary, .dsGlassProminent, .dsIcon(hierarchy: .primary)] {
      try expectOneIdentity([DSTheme.default, theme, .default]) { theme, log in
        Button {} label: { IdentityProbe(log: log) }
          .buttonStyle(style)
          .labelStyle(.titleAndIcon)
          .dsTheme(theme)
      }
    }
  }

  #if !os(watchOS)
  @Test(arguments: DSButtonHierarchy.allCases)
  func `disabling a menu or changing its theme keeps the state apple's menu keeps`(hierarchy: DSButtonHierarchy) async throws {
    let theme = DSTheme(colors: DSColorTheme(accent: .orange, accentProminentLabel: .black))
    let values = [(theme, true), (theme, false), (.default, true)]
    let apple = try await hostedIdentities(values) { value, log in
      hierarchy.kind.styled(Menu {} label: { IdentityProbe(log: log) }.menuStyle(.button))
        .disabled(!value.1)
        .dsTheme(value.0)
    }
    let styled = try await hostedIdentities(values) { value, log in
      Menu {} label: { IdentityProbe(log: log) }
        .menuStyle(.ds(hierarchy))
        .disabled(!value.1)
        .dsTheme(value.0)
    }
    try #require(apple > 0)
    #expect(styled == apple)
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
    #expect(try identities(values, content: content) == 1)
  }

  private func identities<Value>(
    _ values: [Value],
    @ViewBuilder content: (Value, IdentityLog) -> some View
  ) throws -> Int {
    let log = IdentityLog()
    let renderer = try ImageRenderer(content: content(#require(values.first), log))
    for value in values {
      renderer.content = content(value, log)
      _ = try #require(renderer.cgImage)
    }
    return log.identities.count
  }

  #if !os(watchOS)
  private func hostedIdentities<Value>(
    _ values: [Value],
    @ViewBuilder content: (Value, IdentityLog) -> some View
  ) async throws -> Int {
    let log = IdentityLog()
    let window = try HostWindow(content(#require(values.first), log))
    for value in values {
      window.show(content(value, log))
      try await window.settle()
    }
    return log.identities.count
  }
  #endif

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
#endif
