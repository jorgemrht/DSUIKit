#if !os(watchOS)
import CoreImage
import CoreImage.CIFilterBuiltins

enum DSQRCorrection: String {
  case medium = "M"
  case high = "H"
}

struct DSQRMatrix: Equatable, Sendable {
  static let finderSide = 7
  static let iconShare = 0.26
  static let quietZone = 4

  private static let context = CIContext()

  let side: Int
  let dark: [Bool]

  func isDark(row: Int, column: Int) -> Bool {
    dark[row * side + column]
  }

  func isFinder(row: Int, column: Int) -> Bool {
    let far = side - Self.finderSide
    let isTop = row < Self.finderSide
    let isLeft = column < Self.finderSide

    return (isTop && isLeft) || (isTop && column >= far) || (row >= far && isLeft)
  }

  func isUnderIcon(row: Int, column: Int) -> Bool {
    let reach = Double(side) * Self.iconShare / 2 + 0.5
    let middle = Double(side) / 2

    return abs(Double(row) + 0.5 - middle) < reach && abs(Double(column) + 0.5 - middle) < reach
  }

  func unit(in rect: CGRect) -> CGFloat {
    min(rect.width, rect.height) / CGFloat(side + 2 * Self.quietZone)
  }

  func frame(row: Int, column: Int, span: Int = 1, in rect: CGRect) -> CGRect {
    let unit = unit(in: rect)

    return CGRect(
      x: rect.minX + CGFloat(column + Self.quietZone) * unit,
      y: rect.minY + CGFloat(row + Self.quietZone) * unit,
      width: CGFloat(span) * unit,
      height: CGFloat(span) * unit
    )
  }

  var finderOrigins: [(row: Int, column: Int)] {
    let far = side - Self.finderSide
    return [(0, 0), (0, far), (far, 0)]
  }

  func finderCenter(at origin: (row: Int, column: Int), in rect: CGRect) -> CGRect {
    frame(row: origin.row + 2, column: origin.column + 2, span: 3, in: rect)
  }

  static func make(_ text: String, correction: DSQRCorrection) -> Self? {
    let filter = CIFilter.qrCodeGenerator()
    filter.message = Data(text.utf8)
    filter.correctionLevel = correction.rawValue
    guard let output = filter.outputImage,
          let image = output.cgImage ?? context.createCGImage(output, from: output.extent)
    else { return nil }

    let width = image.width
    var pixels = [UInt8](repeating: 255, count: width * width)
    let isDrawn = pixels.withUnsafeMutableBytes { buffer in
      guard let bitmap = CGContext(
        data: buffer.baseAddress,
        width: width,
        height: width,
        bitsPerComponent: 8,
        bytesPerRow: width,
        space: CGColorSpaceCreateDeviceGray(),
        bitmapInfo: CGImageAlphaInfo.none.rawValue
      ) else { return false }
      bitmap.interpolationQuality = .none
      bitmap.draw(image, in: CGRect(x: 0, y: 0, width: width, height: width))
      return true
    }
    guard isDrawn else { return nil }

    let side = width - 2
    guard side > 0 else { return nil }
    let dark = (0 ..< side * side).map { index in
      pixels[(index / side + 1) * width + index % side + 1] < 128
    }
    return Self(side: side, dark: dark)
  }
}
#endif
