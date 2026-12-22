#if !os(tvOS) && !os(visionOS)
@testable import DSUIKit
import SwiftUI
import Testing

/// The label of the switch is a rectangle filled with the tint, so the pixels show the tint the switch gets.
/// `ImageRenderer` leaves the switch itself out, and on tvOS its label too; `FormStateTests` looks at the switch of iOS.
/// On visionOS, drawing Apple's switch in a test reports an issue.
@MainActor
struct SwitchTintTests {
  private static let theme = DSTheme(colors: DSColorTheme(accent: .orange))

  @Test(arguments: [true, false])
  func `a switch looks like apple's until something tints it`(isOn: Bool) throws {
    let apple = try pixels(of: toggle(isOn).toggleStyle(.switch))

    #expect(try pixels(of: toggle(isOn).toggleStyle(.dsSwitch)) == apple)
    #expect(try pixels(of: toggle(isOn).toggleStyle(.dsSwitch).dsTheme(.default)) == apple)
  }

  @Test func `a switch keeps the tint around it`() throws {
    let apple = try pixels(of: toggle().toggleStyle(.switch).tint(.purple))

    #expect(try apple != pixels(of: toggle().toggleStyle(.switch)))
    #expect(try pixels(of: toggle().toggleStyle(.dsSwitch).tint(.purple)) == apple)
    #expect(try pixels(of: toggle().toggleStyle(.dsSwitch).dsTheme(.default).tint(.purple)) == apple)
  }

  @Test func `a switch takes the accent the theme sets`() throws {
    #expect(try pixels(of: toggle().toggleStyle(.dsSwitch).dsTheme(Self.theme))
      == pixels(of: toggle().toggleStyle(.switch).tint(.orange)))
  }

  @Test func `the tint of a switch wins over the theme and the tint around it`() throws {
    let apple = try pixels(of: toggle().toggleStyle(.switch).tint(.purple))

    #expect(try pixels(of: toggle().toggleStyle(.dsSwitch(tint: .purple))) == apple)
    #expect(try pixels(of: toggle().toggleStyle(.dsSwitch(tint: .purple)).dsTheme(Self.theme).tint(.green)) == apple)
  }

  private func toggle(_ isOn: Bool = true) -> some View {
    Toggle(isOn: .constant(isOn)) { Rectangle().fill(.tint).frame(width: 20, height: 20) }
  }

  private func pixels(of content: some View) throws -> Data {
    let renderer = ImageRenderer(content: content.frame(width: 200, height: 80).environment(\.colorScheme, .light))
    return try #require(renderer.cgImage?.dataProvider?.data as Data?)
  }
}
#endif
