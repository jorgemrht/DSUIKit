#if !os(watchOS)
@testable import DSUIKit
import Testing

struct ModuleCase: Sendable {
  let row: Int
  let column: Int
  let expected: Bool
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
}
#endif
