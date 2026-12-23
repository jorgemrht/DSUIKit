import SwiftUI
import Testing

@MainActor
struct Rendering {
  private let image: CGImage
  private let bytes: [UInt8]

  init(_ content: some View, width: CGFloat, height: CGFloat, colorScheme: ColorScheme = .light) throws {
    let renderer = ImageRenderer(content: content
      .frame(width: width, height: height)
      .environment(\.colorScheme, colorScheme))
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
    self.image = image
    self.bytes = bytes
  }

  var pixels: Pixels {
    Pixels(bytes: bytes)
  }

  func color(x: CGFloat, y: CGFloat) -> [Int] {
    let column = min(Int(x * CGFloat(image.width)), image.width - 1)
    let row = min(Int(y * CGFloat(image.height)), image.height - 1)
    let start = (row * image.width + column) * 4
    return bytes[start ..< start + 4].map(Int.init)
  }
}
