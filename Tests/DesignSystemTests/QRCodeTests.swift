#if !os(watchOS)
@testable import DSUIKit
import SwiftUI
import Testing

struct ModuleCase: Sendable {
  let row: Int
  let column: Int
  let expected: Bool
}

struct CapacityCase: Sendable {
  let length: Int
  let correction: DSQRCorrection
  let fits: Bool
}

struct AppearanceCase {
  let appearance: DSQRCodeAppearance
  let modules: Color
  let corners: Color
  let background: Color
}

struct QRCodeTests {
  @Test func `a short text makes the smallest code`() throws {
    let matrix = try #require(DSQRMatrix.make("a", correction: .medium))

    #expect(matrix.side == 21)
    #expect(matrix.dark.count == 441)
  }

  @Test(arguments: [
    ModuleCase(row: 0, column: 0, expected: true),
    ModuleCase(row: 1, column: 1, expected: false),
    ModuleCase(row: 3, column: 3, expected: true),
    ModuleCase(row: 0, column: 20, expected: true),
    ModuleCase(row: 3, column: 17, expected: true),
    ModuleCase(row: 20, column: 0, expected: true),
    ModuleCase(row: 17, column: 3, expected: true),
    ModuleCase(row: 7, column: 7, expected: false)
  ])
  func `the code has its finders at the two top corners and the bottom left`(scenario: ModuleCase) throws {
    let matrix = try #require(DSQRMatrix.make("a", correction: .medium))

    #expect(matrix.isDark(row: scenario.row, column: scenario.column) == scenario.expected)
  }

  @Test(arguments: [
    ModuleCase(row: 0, column: 0, expected: true),
    ModuleCase(row: 6, column: 20, expected: true),
    ModuleCase(row: 20, column: 6, expected: true),
    ModuleCase(row: 20, column: 20, expected: false),
    ModuleCase(row: 10, column: 10, expected: false)
  ])
  func `only three corners hold a finder`(scenario: ModuleCase) {
    let matrix = DSQRMatrix(side: 21, dark: [])

    #expect(matrix.isFinder(row: scenario.row, column: scenario.column) == scenario.expected)
  }

  @Test(arguments: [
    ModuleCase(row: 10, column: 10, expected: true),
    ModuleCase(row: 8, column: 12, expected: true),
    ModuleCase(row: 6, column: 10, expected: false),
    ModuleCase(row: 10, column: 14, expected: false),
    ModuleCase(row: 0, column: 0, expected: false)
  ])
  func `the icon covers only the middle of the code`(scenario: ModuleCase) {
    let matrix = DSQRMatrix(side: 21, dark: [])

    #expect(matrix.isUnderIcon(row: scenario.row, column: scenario.column) == scenario.expected)
  }

  @Test(arguments: [
    CapacityCase(length: 2331, correction: .medium, fits: true),
    CapacityCase(length: 2332, correction: .medium, fits: false),
    CapacityCase(length: 1273, correction: .high, fits: true),
    CapacityCase(length: 1274, correction: .high, fits: false)
  ])
  func `a text that does not fit makes no code`(scenario: CapacityCase) {
    let matrix = DSQRMatrix.make(String(repeating: "a", count: scenario.length), correction: scenario.correction)

    #expect((matrix != nil) == scenario.fits)
  }

  @Test(arguments: DSQRCodeVariant.allCases)
  func `the modules leave the corners to their own shape`(variant: DSQRCodeVariant) {
    let matrix = DSQRMatrix(side: 21, dark: Array(repeating: true, count: 441))
    let modules = DSQRModules(matrix: matrix, variant: variant, leavesRoomForIcon: false)

    #expect(!modules.draws(row: 0, column: 0))
    #expect(!modules.draws(row: 3, column: 17))
    #expect(!modules.draws(row: 17, column: 3))
    #expect(modules.draws(row: 17, column: 17))
  }

  @Test func `the cache makes each code once and drops the oldest`() {
    var cache = DSQRCache(capacity: 2)
    var made: [String] = []
    func request(_ text: String, _ correction: DSQRCorrection = .medium) {
      _ = cache.matrix(for: text, correction: correction) { text, correction in
        made.append(text + correction.rawValue)
        return DSQRMatrix(side: 1, dark: [true])
      }
    }

    request("a")
    request("b")
    request("a")
    #expect(made == ["aM", "bM"])

    request("c")
    request("a")
    #expect(made == ["aM", "bM", "cM"])

    request("b")
    request("b", .high)
    #expect(made == ["aM", "bM", "cM", "bM", "bH"])
  }

  @Test func `the cache tells apart two texts that look the same and have other bytes`() {
    var cache = DSQRCache(capacity: 2)
    var made: [[UInt8]] = []
    for text in ["\u{e9}", "e\u{301}"] {
      _ = cache.matrix(for: text, correction: .medium) { text, _ in
        made.append(Array(text.utf8))
        return nil
      }
    }

    #expect(made == [[0xC3, 0xA9], [0x65, 0xCC, 0x81]])
  }

  @Test func `the cache remembers that a text does not fit`() {
    var cache = DSQRCache(capacity: 1)
    var count = 0
    for _ in 0 ..< 2 {
      let matrix = cache.matrix(for: "a", correction: .medium) { _, _ in
        count += 1
        return nil
      }
      #expect(matrix == nil)
    }

    #expect(count == 1)
  }

  @Test(arguments: [
    AppearanceCase(appearance: .default, modules: .black, corners: .black, background: .white),
    AppearanceCase(appearance: .init(modules: .indigo), modules: .indigo, corners: .indigo, background: .white),
    AppearanceCase(appearance: .init(corners: .indigo), modules: .black, corners: .indigo, background: .white),
    AppearanceCase(appearance: .init(background: .yellow), modules: .black, corners: .black, background: .yellow)
  ])
  func `the corners follow the modules unless they are set`(scenario: AppearanceCase) throws {
    for scheme in ColorScheme.allCases {
      #expect(try rgba(scenario.appearance.modules, in: scheme) == rgba(scenario.modules, in: scheme))
      #expect(try rgba(scenario.appearance.corners, in: scheme) == rgba(scenario.corners, in: scheme))
      #expect(try rgba(scenario.appearance.background, in: scheme) == rgba(scenario.background, in: scheme))
    }
  }

  @Test(arguments: [
    (DSQRCodeVariant.square, DSQRCodeVariant.square),
    (.rounded, .rounded),
    (.circular, .rounded)
  ])
  func `the corners take the shape of the modules by default`(variant: DSQRCodeVariant, expected: DSQRCodeVariant) {
    #expect(variant.defaultCorner == expected)
  }

  @Test(arguments: DSQRCodeVariant.allCases)
  func `a corner icon takes the place of the center and keeps the frame`(variant: DSQRCodeVariant) {
    let matrix = DSQRMatrix(side: 21, dark: Array(repeating: true, count: 441))
    let rect = CGRect(x: 0, y: 0, width: 29, height: 29)

    for origin in matrix.finderOrigins {
      let center = matrix.finderCenter(at: origin, in: rect)
      let middle = CGPoint(x: center.midX, y: center.midY)
      let edge = CGPoint(x: center.midX, y: center.minY - 1.5)
      let plain = DSQRFinders(matrix: matrix, variant: variant, leavesRoomForIcon: false).path(in: rect)
      let withIcon = DSQRFinders(matrix: matrix, variant: variant, leavesRoomForIcon: true).path(in: rect)

      #expect(center.size == CGSize(width: 3, height: 3))
      #expect(plain.contains(middle, eoFill: true))
      #expect(!withIcon.contains(middle, eoFill: true))
      #expect(withIcon.contains(edge, eoFill: true))
    }
  }
}
#endif
