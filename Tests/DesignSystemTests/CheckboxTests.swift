@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct CheckboxTests {
  @Test func `each state has its symbol, and mixed wins over on and off`() {
    #expect(DSCheckboxState(isOn: false, isMixed: false).symbol == DSSystemSymbol("square"))
    #expect(DSCheckboxState(isOn: true, isMixed: false).symbol == DSSystemSymbol("checkmark.square.fill"))
    #expect(DSCheckboxState(isOn: false, isMixed: true).symbol == DSSystemSymbol("minus.square.fill"))
    #expect(DSCheckboxState(isOn: true, isMixed: true).symbol == DSSystemSymbol("minus.square.fill"))
  }

  #if !os(visionOS)
  @Test(arguments: [DSCheckboxState.on, .mixed], ColorScheme.allCases)
  func `the mark shows on a tint of the same color as the default mark`(
    state: DSCheckboxState,
    scheme: ColorScheme
  ) throws {
    let tint = scheme == .dark ? Color.white : .black
    let symbol = DSCheckboxSymbol(state: state, tint: AnyShapeStyle(tint), mark: .init(tint: .dsAccent))
    let solid = Image(systemSymbol: .solid).imageScale(.large).foregroundStyle(tint)

    #expect(try pixels(of: symbol, in: scheme) != pixels(of: solid, in: scheme))
  }
  #else
  @Test(arguments: [Color.dsAccent, .dsError, .dsSuccess, .dsWarning, .dsInfo])
  func `the mark stands out from the tint and not from the glass`(tint: Color) {
    var environment = EnvironmentValues()
    environment.colorScheme = .dark
    let mark = luminance(DSOnTintShapeStyle(tint: tint).resolve(in: environment)) + 0.05
    let box = luminance(tint.resolve(in: environment)) + 0.05

    #expect(max(mark, box) / min(mark, box) >= 4.5)
  }

  private func luminance(_ color: Color.Resolved) -> Float {
    0.2126 * color.linearRed + 0.7152 * color.linearGreen + 0.0722 * color.linearBlue
  }
  #endif

  @Test(arguments: [DSCheckboxState.on, .mixed])
  func `the mark takes the color the theme sets, or contrasts with the app's own tint`(state: DSCheckboxState) throws {
    let theme = DSTheme(colors: DSColorTheme(successProminentLabel: .black))
    let ownTint = DSCheckboxSymbol(state: state, tint: AnyShapeStyle(.yellow), mark: .init(tint: Color.yellow))
    let role = DSCheckboxSymbol(state: state, tint: AnyShapeStyle(.yellow), mark: .init(tint: .dsSuccess))

    #expect(try pixels(of: ownTint).darkest < 0.05)
    #expect(try pixels(of: role.dsTheme(theme)).darkest < 0.05)
    #if !os(visionOS)
    #expect(try pixels(of: role).darkest > 0.3)
    #endif
  }

  @Test(arguments: ColorScheme.allCases)
  func `the empty box stands out from the background`(scheme: ColorScheme) throws {
    for theme in [DSTheme.default, .custom] {
      let box = DSCheckboxSymbol(state: .off, tint: AnyShapeStyle(.dsAccent), mark: .init(tint: .dsAccent))
      let drawn = try pixels(of: box.dsTheme(theme), in: scheme)
      #expect((drawn.lightest + 0.05) / (drawn.darkest + 0.05) >= 3)
    }
  }

  #if os(tvOS)
  @Test func `the text of a checkbox leaves a margin to the plate that shows the focus`() throws {
    let log = FrameLog()
    let checkbox = Toggle(isOn: .constant(true)) { Color.clear.frame(height: 100).logsFrame("label", in: log) }
      .toggleStyle(.dsCheckbox)
      .logsFrame("checkbox", in: log)
    _ = try #require(ImageRenderer(content: checkbox.frame(width: 400)).cgImage)
    let label = try #require(log.frames["label"])
    let plate = try #require(log.frames["checkbox"])

    #expect(plate.maxX - label.maxX == .spacingM)
    #expect(label.minY - plate.minY == .spacingXS)
  }
  #endif

  #if !os(macOS)
  @Test func `a checkbox without its label takes only the room of the box`() throws {
    let log = FrameLog()
    let checkbox = Toggle(isOn: .constant(true)) { Text(verbatim: "Accept the terms and the privacy policy") }
      .toggleStyle(.dsCheckbox)
      .labelsHidden()
      .logsFrame("checkbox", in: log)
    _ = try #require(ImageRenderer(content: checkbox.frame(width: 400)).cgImage)
    let frame = try #require(log.frames["checkbox"])

    #expect(frame.width >= .controlSizeS)
    #expect(frame.width < 150)
  }

  private nonisolated static var schemes: [ColorScheme] {
    #if os(watchOS)
    [.dark]
    #else
    ColorScheme.allCases
    #endif
  }

  @Test(arguments: schemes)
  func `a checkbox looks different when it is off, on and mixed`(scheme: ColorScheme) throws {
    let off = try pixels(of: checkbox([false, false]), in: scheme)
    let on = try pixels(of: checkbox([true, true]), in: scheme)
    let mixed = try pixels(of: checkbox([true, false]), in: scheme)

    #expect(off != on)
    #expect(off != mixed)
    #expect(on != mixed)
  }

  @Test(arguments: [DSCheckboxState.off, .on, .mixed])
  func `the box and the text of a checkbox dim while it is pressed`(state: DSCheckboxState) throws {
    let resting = row(state, isPressed: false)
    let pressed = try pixels(of: row(state, isPressed: true))

    #expect(try pressed != pixels(of: resting))
    #expect(try pressed == pixels(of: resting.opacity(0.70)))
  }

  private func row(_ state: DSCheckboxState, isPressed: Bool) -> some View {
    DSCheckboxRow(state: state, tint: AnyShapeStyle(.blue), mark: .init(tint: Color.blue), isPressed: isPressed) {
      Rectangle().frame(width: 20, height: 20)
    }
  }

  private func checkbox(_ values: [Bool]) -> some View {
    Toggle(sources: values.map { Binding.constant($0) }, isOn: \.self) { Color.clear.frame(height: 1) }
      .toggleStyle(.dsCheckbox)
  }
  #endif

  private struct Pixels: Equatable {
    let bytes: [UInt8]

    var darkest: Double {
      luminances.min() ?? 0
    }

    var lightest: Double {
      luminances.max() ?? 0
    }

    private var luminances: [Double] {
      stride(from: 0, to: bytes.count, by: 4).map { index in
        let channels = bytes[index ..< index + 3].map { pow(Double($0) / 255, 2.2) }
        return 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2]
      }
    }
  }

  private func pixels(of content: some View, in scheme: ColorScheme = .light) throws -> Pixels {
    let renderer = ImageRenderer(content: content
      .frame(width: 60, height: 60)
      .background(scheme == .dark ? .black : .white)
      .environment(\.colorScheme, scheme))
    renderer.scale = 4
    let image = try #require(renderer.cgImage)
    let space = try #require(CGColorSpace(name: CGColorSpace.sRGB))
    var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
    let context = try #require(CGContext(
      data: &bytes,
      width: image.width,
      height: image.height,
      bitsPerComponent: 8,
      bytesPerRow: image.width * 4,
      space: space,
      bitmapInfo: CGBitmapInfo(alpha: .premultipliedLast)
    ))
    context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    return Pixels(bytes: bytes)
  }
}

private extension DSSystemSymbol {
  static let solid = Self("square.fill")
}
