#if os(visionOS)
@testable import DSUIKit
import SwiftUI
import Testing

/// visionOS fills every button that has a border with its tint and draws a destructive label in red over it. Only a
/// visionOS simulator can catch it: `swift test` on macOS skips these tests. `ImageRenderer` does not draw the fill of
/// `.bordered`, so only the prominent buttons are read from their pixels.
@MainActor
struct VisionButtonTests {
  private static let minimumContrast: Float = 4.5
  private static let theme = DSTheme(colors: DSColorTheme(accent: .indigo, error: .yellow))

  @Test(arguments: [DSButtonKind.prominent, .glassProminent])
  func `a destructive label stands out from a prominent button`(kind: DSButtonKind) throws {
    for theme in [DSTheme.default, Self.theme] {
      let button = try colors(of: DSButtonStyle(kind: kind), role: .destructive, theme: theme)
      #expect(button.contrast >= Self.minimumContrast)
    }
  }

  @Test func `the theme's colors fill the primary button`() throws {
    let accent = try colors(of: .dsPrimary, role: nil, theme: Self.theme)
    let error = try colors(of: .dsPrimary, role: .destructive, theme: Self.theme)
    #expect(try accent.background == colors(of: .dsPrimary(tint: .indigo), role: nil).background)
    #expect(try error.background == colors(of: .dsPrimary(tint: .yellow), role: nil).background)
  }

  @Test(arguments: [DSButtonKind.prominent, .bordered, .glass, .glassProminent])
  func `a destructive label stands out from an explicit tint`(kind: DSButtonKind) throws {
    var environment = EnvironmentValues()
    environment.colorScheme = .dark

    for color in [Color.red, .green, .purple, .blue] {
      let tint = try #require(DSTint.resolved(DSTint(color), role: .destructive, kind: kind))
      let label = try #require(tint.label(role: .destructive, kind: kind, in: .default))
      let button = ButtonColors(background: color.resolve(in: environment), label: label.resolve(in: environment))
      #expect(button.contrast >= Self.minimumContrast)
    }
  }

  @Test(arguments: [DSButtonKind.bordered, .glass])
  func `only a prominent button takes the accent on its own`(kind: DSButtonKind) {
    #expect(DSTint.resolved(nil, role: nil, kind: kind) == nil)
    #expect(DSTint.resolved(nil, role: nil, kind: .prominent)?.family == .accent)
    #expect(DSTint.resolved(DSTint(.dsSuccess), role: nil, kind: kind)?.family == .success)
  }

  @Test(arguments: [DSButtonKind.bordered, .glass])
  func `a destructive secondary button takes the soft error colors`(kind: DSButtonKind) throws {
    let tint = try #require(DSTint.resolved(nil, role: .destructive, kind: kind))
    let colors = DSColorTheme(errorLabel: .mint)

    #expect(tint.family == nil)
    #expect(tint.label(role: .destructive, kind: kind, in: colors) == .mint)
    #expect(tint.label(role: .destructive, kind: kind, in: .default)?.resolve(in: EnvironmentValues()) == .init(
      red: 1,
      green: 1,
      blue: 1
    ))
  }

  private struct ButtonColors {
    let background: Color.Resolved
    let label: Color.Resolved

    var contrast: Float {
      let background = Self.luminance(of: background) + 0.05
      let label = Self.luminance(of: label) + 0.05
      return max(background, label) / min(background, label)
    }

    private static func luminance(of color: Color.Resolved) -> Float {
      0.2126 * color.linearRed + 0.7152 * color.linearGreen + 0.0722 * color.linearBlue
    }
  }

  /// The label is a plain rectangle, so the middle of the button is the label's color and the space around it, the
  /// background's.
  private func colors(of style: DSButtonStyle, role: ButtonRole?, theme: DSTheme = .default) throws -> ButtonColors {
    let button = Button(role: role) {} label: {
      Rectangle().frame(width: 40, height: 20).padding(.horizontal, 40)
    }
    let renderer = ImageRenderer(content: button
      .buttonStyle(style)
      .dsTheme(theme)
      .frame(width: 240, height: 80)
      .background(.black)
      .environment(\.colorScheme, .dark))
    let image = try #require(renderer.cgImage)
    return try ButtonColors(
      background: color(in: image, x: image.width / 2 - 40, y: image.height / 2),
      label: color(in: image, x: image.width / 2, y: image.height / 2)
    )
  }

  private func color(in image: CGImage, x: Int, y: Int) throws -> Color.Resolved {
    var pixel = [UInt8](repeating: 0, count: 4)
    let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
    let context = try #require(CGContext(
      data: &pixel,
      width: 1,
      height: 1,
      bitsPerComponent: 8,
      bytesPerRow: 4,
      space: space,
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ))
    context.draw(image, in: CGRect(x: -x, y: y - image.height + 1, width: image.width, height: image.height))
    return Color.Resolved(
      red: Float(pixel[0]) / 255,
      green: Float(pixel[1]) / 255,
      blue: Float(pixel[2]) / 255
    )
  }
}
#endif
