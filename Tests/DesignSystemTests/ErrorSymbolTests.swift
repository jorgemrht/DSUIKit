@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct ErrorSymbolTests {
  @Test func `an error adds one red symbol to a field`() throws {
    let titleSymbol = try redPixels(in: field(title: "", message: nil, state: .error))
    let messageSymbol = try redPixels(in: field(title: nil, message: "", state: .error))
    let symbols = try redPixels(in: field(title: "", message: "", state: .error))
    #expect(titleSymbol > 0)
    #expect(messageSymbol > 0)
    #expect(symbols > 0)
    #expect(symbols < titleSymbol + messageSymbol)
    #expect(try redPixels(in: field(title: "", message: "", state: .normal)) == 0)
    #expect(try redPixels(in: field(title: "", message: "", state: .error).disabled(true)) == 0)
  }

  @Test func `a validation that fails adds the symbol to its message`() throws {
    let result = DSValidationResult.invalid("")
    let message = Color.clear.frame(height: 20).dsFieldMessage(result)
    let validated = field(title: nil, message: nil, state: .normal).dsFieldContext(result: result, focus: .local)
    #expect(try redPixels(in: message) > 0)
    #expect(try redPixels(in: validated) > 0)
  }

  private func field(title: LocalizedStringResource?, message: LocalizedStringResource?, state: DSTextFieldState) -> some View {
    Color.clear.frame(height: 20).dsTextField(title: title, message: message, state: state)
  }

  private func redPixels(in content: some View) throws -> Int {
    let renderer = ImageRenderer(content: content
      .frame(width: 200, height: 100)
      .background(.black)
      .environment(\.colorScheme, .dark))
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
    return stride(from: 0, to: bytes.count, by: 4).count { bytes[$0] > 200 && bytes[$0 + 1] < 120 && bytes[$0 + 2] < 120 }
  }
}
