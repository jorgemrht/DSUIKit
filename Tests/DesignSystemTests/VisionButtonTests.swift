#if os(visionOS)
@testable import DSUIKit
import SwiftUI
import Testing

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

  @Test(arguments: [DSButtonKind.prominent, .glassProminent], [ColorSchemeContrast.standard, .increased])
  func `a label stands out from the accent and from a tint`(kind: DSButtonKind, contrast: ColorSchemeContrast) throws {
    let accented = DSTheme(colors: DSColorTheme(accent: .yellow))
    #expect(try colors(of: DSButtonStyle(kind: kind), role: nil, contrast: contrast).contrast >= Self.minimumContrast)
    #expect(try colors(of: DSButtonStyle(kind: kind), role: nil, theme: accented, contrast: contrast)
      .contrast >= Self.minimumContrast)
    for tint in [DSColorFamilyShapeStyle.dsSuccess, .dsWarning, .dsInfo] {
      let button = try colors(of: DSButtonStyle(kind: kind, tint: DSTint(tint)), role: nil, contrast: contrast)
      #expect(button.contrast >= Self.minimumContrast)
    }
  }

  @Test(arguments: [DSButtonKind.bordered, .glass])
  func `a label stands out from the tint of a secondary button`(kind: DSButtonKind) throws {
    for contrast in [ColorSchemeContrast.standard, .increased] {
      var environment = EnvironmentValues()
      environment.colorScheme = .dark
      environment._colorSchemeContrast = contrast

      for role in [DSColorFamilyShapeStyle.dsWarning, .dsSuccess, .dsInfo] {
        let label = try #require(DSTint(role)?.label(role: nil, kind: kind, in: .default))
        let button = ButtonColors(background: role.resolve(in: environment), label: label.resolve(in: environment))
        #expect(button.contrast >= Self.minimumContrast)
      }
    }
  }

  @Test func `the prominent label of the theme wins over the contrast`() throws {
    let theme = DSTheme(colors: DSColorTheme(accent: .yellow, accentProminentLabel: .white))
    let button = try colors(of: .dsPrimary, role: nil, theme: theme)
    #expect(button.label.linearBlue > 0.95)
  }

  @Test func `a tint that is not a color keeps the system's label`() throws {
    let tint = try #require(DSTint(LinearGradient(colors: [.red, .blue], startPoint: .top, endPoint: .bottom)))
    #expect(tint.label(role: nil, kind: .prominent, in: .default) == nil)
  }

  @Test func `a destructive tertiary button has a normal text and a red symbol`() throws {
    let image = try image(of: destructiveLabel.buttonStyle(.dsTertiary))
    let symbol = try color(in: image, x: image.width / 2 - 45, y: image.height / 2)
    let text = try color(in: image, x: image.width / 2 + 25, y: image.height / 2)

    #expect(symbol.red > 0.8 && symbol.green < 0.5 && symbol.blue < 0.5)
    #expect(text.red > 0.8 && text.green > 0.8 && text.blue > 0.8)
  }

  @Test func `a destructive tertiary button takes the label of the theme`() throws {
    let theme = DSTheme(colors: DSColorTheme(label: .green, error: .blue))
    let image = try image(of: destructiveLabel.buttonStyle(.dsTertiary).dsTheme(theme))
    let symbol = try color(in: image, x: image.width / 2 - 45, y: image.height / 2)
    let text = try color(in: image, x: image.width / 2 + 25, y: image.height / 2)

    #expect(symbol.blue > symbol.green && symbol.blue > symbol.red)
    #expect(text.green > text.blue && text.green > text.red)
  }

  @Test func `an unavailable destructive tertiary button looks like apple's`() throws {
    let styled = try image(of: destructiveLabel.buttonStyle(.dsTertiary).disabled(true))
    let apple = try image(of: destructiveLabel.buttonStyle(.borderless).disabled(true))
    for offset in [-45, 25] {
      let x = styled.width / 2 + offset
      #expect(try color(in: styled, x: x, y: styled.height / 2) == color(in: apple, x: x, y: apple.height / 2))
    }
  }

  @Test func `only a destructive icon button without a border takes the soft error background`() {
    #expect(DSButtonStyle.dsIcon.drawnKind(role: .destructive) == .bordered)
    #expect(DSButtonStyle.dsIcon.drawnKind(role: nil) == .borderless)
    #expect(DSButtonStyle.dsIcon(hierarchy: .primary).drawnKind(role: .destructive) == .prominent)
    #expect(DSButtonStyle.dsTertiary.drawnKind(role: .destructive) == .borderless)
  }

  @Test func `a destructive icon button keeps the size of the plain one`() throws {
    let log = FrameLog()
    let content = HStack {
      Button(role: .destructive) {} label: { Color.red.frame(width: 16, height: 16) }
        .buttonStyle(.dsIcon)
        .logsFrame("destructive", in: log)
      Button {} label: { Color.red.frame(width: 16, height: 16) }
        .buttonStyle(.dsIcon)
        .logsFrame("plain", in: log)
    }
    _ = try #require(ImageRenderer(content: content).cgImage)
    let destructive = try #require(log.frames["destructive"])
    #expect(destructive.width >= .controlSizeS && destructive.height >= .controlSizeS)
    #expect(try destructive.size == #require(log.frames["plain"]).size)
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
      let tint = try #require(DSTint.resolved(DSTint(color), role: .destructive, kind: kind, in: .default))
      let label = try #require(tint.label(role: .destructive, kind: kind, in: .default))
      let button = ButtonColors(background: color.resolve(in: environment), label: label.resolve(in: environment))
      #expect(button.contrast >= Self.minimumContrast)
    }
  }

  @Test(arguments: [DSButtonKind.bordered, .glass])
  func `only a prominent button takes the accent on its own`(kind: DSButtonKind) {
    #expect(DSTint.resolved(nil, role: nil, kind: kind, in: .default) == nil)
    #expect(DSTint.resolved(nil, role: nil, kind: .prominent, in: .default)?.family == .accent)
    #expect(DSTint.resolved(DSTint(.dsSuccess), role: nil, kind: kind, in: .default)?.family == .success)
  }

  @Test(arguments: [DSButtonKind.bordered, .glass])
  func `a destructive secondary button takes the soft error colors`(kind: DSButtonKind) throws {
    let tint = try #require(DSTint.resolved(nil, role: .destructive, kind: kind, in: .default))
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

  private var destructiveLabel: some View {
    Button(role: .destructive) {} label: {
      Label {
        Rectangle().frame(width: 60, height: 20)
      } icon: {
        Rectangle().frame(width: 20, height: 20)
      }
      .labelIconToTitleSpacing(20)
    }
  }

  private func image(of content: some View) throws -> CGImage {
    let renderer = ImageRenderer(content: content
      .frame(width: 240, height: 80)
      .background(.black)
      .environment(\.colorScheme, .dark))
    return try #require(renderer.cgImage)
  }

  private func colors(
    of style: DSButtonStyle,
    role: ButtonRole?,
    theme: DSTheme = .default,
    contrast: ColorSchemeContrast = .standard
  ) throws -> ButtonColors {
    let button = Button(role: role) {} label: {
      Rectangle().frame(width: 40, height: 20).padding(.horizontal, 40)
    }
    let image = try image(of: button
      .buttonStyle(style)
      .dsTheme(theme)
      .environment(\._colorSchemeContrast, contrast))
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
      bitmapInfo: CGBitmapInfo(alpha: .premultipliedLast)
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
