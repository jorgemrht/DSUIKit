#if !os(watchOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct MenuStyleTests {
  @Test(arguments: DSButtonHierarchy.allCases, [true, false])
  func `a menu looks like apple's button menu in the hierarchy's style`(
    hierarchy: DSButtonHierarchy,
    isEnabled: Bool
  ) async throws {
    let menu = SampleMenu().menuStyle(.ds(hierarchy, tint: .purple)).disabled(!isEnabled)
    let apple = hierarchy.kind.styled(SampleMenu().menuStyle(.button)).tint(.purple).disabled(!isEnabled)
    #if os(visionOS)
    let label = isEnabled && hierarchy != .tertiary ? Self.labelOnPurple : nil
    #expect(try await pixels(of: menu) == pixels(of: apple.modifier(DSEnabledForeground(color: label, kind: hierarchy.kind))))
    #else
    #expect(try await pixels(of: menu) == pixels(of: apple))
    #endif
  }

  @Test func `each hierarchy looks different`() async throws {
    let primary = try await pixels(of: SampleMenu().menuStyle(.ds(.primary, tint: .purple)))
    let secondary = try await pixels(of: SampleMenu().menuStyle(.ds(.secondary, tint: .purple)))
    let tertiary = try await pixels(of: SampleMenu().menuStyle(.ds(.tertiary, tint: .purple)))
    #expect(primary != secondary)
    #expect(secondary != tertiary)
    #expect(tertiary != primary)
  }

  @Test func `a menu takes the accent and the prominent label of the theme`() async throws {
    let theme = DSTheme(colors: DSColorTheme(accent: .orange, accentProminentLabel: .black))
    let menu = SampleMenu().menuStyle(.ds(.primary))
    let apple = SampleMenu().foregroundStyle(.black).menuStyle(.button).buttonStyle(.borderedProminent).tint(.orange)

    #expect(try await pixels(of: menu.dsTheme(theme)) == pixels(of: apple))
    #expect(try await pixels(of: menu.dsTheme(theme)) != pixels(of: menu))
  }

  @Test func `a menu takes the corners around it`() async throws {
    let menu = SampleMenu().menuStyle(.ds(.primary, tint: .purple))
    #if os(visionOS)
    let apple = SampleMenu().foregroundStyle(Self.labelOnPurple).menuStyle(.button)
      .buttonStyle(.borderedProminent).tint(.purple)
    #else
    let apple = SampleMenu().menuStyle(.button).buttonStyle(.borderedProminent).tint(.purple)
    #endif
    let fixed = try await pixels(of: menu.dsCornerStyle(.fixed(2)))

    #expect(try await fixed == pixels(of: apple.buttonBorderShape(.roundedRectangle(radius: 2))))
    #expect(try await fixed != pixels(of: menu.dsCornerStyle(.capsule)))
  }

  #if os(visionOS)
  private static var labelOnPurple: Color {
    var environment = EnvironmentValues()
    environment.colorScheme = .light
    return DSOnTintShapeStyle.prefersBlack(on: Color.purple.resolve(in: environment)) ? .black : .white
  }
  #endif

  private struct SampleMenu: View {
    var body: some View {
      Menu {
        Button {} label: { Text(verbatim: "Action") }
      } label: {
        Rectangle().frame(width: 40, height: 14)
      }
    }
  }

  private func pixels(of content: some View) async throws -> Pixels {
    let content = content.frame(width: 200, height: 100).environment(\.colorScheme, .light)
    #if os(macOS)
    return try Pixels(bytes: Array(#require(ImageRenderer(content: content).cgImage?.dataProvider?.data as Data?)))
    #else
    let window = HostWindow(content)
    try await window.settle()
    let image = try #require(window.pixels.flatMap(UIImage.init(data:))?.cgImage)
    return try Pixels(bytes: Array(#require(image.dataProvider?.data as Data?)))
    #endif
  }
}
#endif
