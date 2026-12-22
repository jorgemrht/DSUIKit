@testable import DSUIKit
import SwiftUI
import Testing

/// The tests measure frames, not pixels, with a plain color in place of the texts. macOS has one text size, so the
/// larger fonts of the other platforms are only covered on their simulators and by the tests of the column.
@MainActor
struct FeatureRowTests {
  nonisolated private static let symbols = ["lock", "star", "lock.laptopcomputer", "person.3.fill"]
  nonisolated private static let standardSizes = DynamicTypeSize.allCases.filter { !$0.isAccessibilitySize }
  nonisolated private static let accessibilitySizes = DynamicTypeSize.allCases.filter(\.isAccessibilitySize)
  private static let width: CGFloat = 300

  @Test(arguments: symbols, DynamicTypeSize.allCases)
  func `the symbol of a feature does not cover its text`(symbol: String, size: DynamicTypeSize) throws {
    let row = try row(symbol, size: size)

    #expect(!row.icon.intersects(row.text))
  }

  #if !os(watchOS)
  @Test(arguments: standardSizes, [LayoutDirection.leftToRight, .rightToLeft])
  func `the symbols and the texts of several features line up`(
    size: DynamicTypeSize,
    direction: LayoutDirection
  ) throws {
    let rows = try Self.symbols.map { try row($0, size: size, direction: direction) }
    let first = try #require(rows.first)

    for row in rows {
      #expect(abs(row.icon.midX - first.icon.midX) < 1)
      #expect(row.text == first.text)
      #expect(direction == .leftToRight ? row.icon.maxX <= row.text.minX : row.icon.minX >= row.text.maxX)
    }
  }
  #endif

  #if os(iOS) || os(macOS) || os(visionOS)
  @Test func `with the default text size the text starts after 56 points`() throws {
    let row = try row("lock", size: .large)

    #expect(row.text.minX == .spacingXL + .spacingS)
    #expect(abs(row.icon.midX - .spacingXL / 2) < 1)
  }
  #endif

  @Test(arguments: symbols, accessibilitySizes)
  func `with an accessibility text size the symbol goes above the text`(symbol: String, size: DynamicTypeSize) throws {
    try expectStacked(row(symbol, size: size))
  }

  #if os(watchOS)
  @Test(arguments: symbols, standardSizes)
  func `on the watch the symbol goes above the text`(symbol: String, size: DynamicTypeSize) throws {
    try expectStacked(row(symbol, size: size))
  }
  #endif

  /// The sizes of `.title` on macOS, iOS, visionOS, iOS with its largest standard text size and tvOS.
  @Test(arguments: [CGFloat(22), 28, 29, 34, 76, 80])
  func `the column of the symbol follows its font`(fontSize: CGFloat) {
    let column = DSFeatureIconColumn(fontSize: fontSize)
    let widestSymbol = fontSize * 2.2

    #expect(column.width >= fontSize * 1.3)
    #expect((widestSymbol - column.width) / 2 < column.spacing)
    if fontSize < 30 {
      #expect(column.width == .spacingXL)
      #expect(column.spacing == .spacingS)
    }
  }

  @Test func `the layout changes without losing the state of the label`() throws {
    let log = IdentityLog()
    let renderer = ImageRenderer(content: StateProbe(size: .large, log: log))
    for size in [DynamicTypeSize.large, .accessibility5, .large] {
      renderer.content = StateProbe(size: size, log: log)
      _ = try #require(renderer.cgImage)
    }

    #expect(log.sizes == [.large, .accessibility5])
    #expect(log.identities.count == 1)
  }

  #if !os(watchOS)
  @Test func `a welcome screen that scrolls does not cut a symbol wider than its column`() throws {
    let log = FrameLog()
    let renderer = ImageRenderer(content: DSWelcomeView(title: "Title") {} features: {
      Color.clear.frame(height: 600).background {
        GeometryReader { proxy in
          let _ = log.frames["scroll view"] = proxy.bounds(of: .scrollView)
          Color.clear
        }
      }
    } actions: {
      Button {} label: { Text(verbatim: "Continue") }
    }
    .frame(width: 400, height: 500))
    _ = try #require(renderer.cgImage)
    let scrollView = try #require(log.frames["scroll view"])

    #expect(scrollView.height < 500)
    #expect(scrollView.minX <= -.spacingXL)
    #expect(scrollView.width == 400)
  }
  #endif

  private func expectStacked(_ row: (icon: CGRect, text: CGRect)) {
    #expect(row.icon.maxY <= row.text.minY)
    #expect(row.icon.minX >= 0)
    #expect(row.text.minX == 0)
    #expect(row.text.width == Self.width)
  }

  private func row(
    _ symbol: String,
    size: DynamicTypeSize,
    direction: LayoutDirection = .leftToRight
  ) throws -> (icon: CGRect, text: CGRect) {
    let log = FrameLog()
    let renderer = ImageRenderer(content: Label {
      Color.clear.frame(height: 40).logsFrame("text", in: log)
    } icon: {
      Image(systemSymbol: DSSystemSymbol(symbol)).logsFrame("icon", in: log)
    }
    .labelStyle(DSFeatureLabelStyle())
    .frame(width: Self.width)
    .environment(\.layoutDirection, direction)
    .environment(\.dynamicTypeSize, size))
    _ = try #require(renderer.cgImage)
    return try (#require(log.frames["icon"]), #require(log.frames["text"]))
  }
}

private final class IdentityLog {
  var identities: Set<UUID> = []
  var sizes: Set<DynamicTypeSize> = []
}

private struct StateProbe: View {
  let size: DynamicTypeSize
  let log: IdentityLog

  var body: some View {
    Label { Identified(log: log) } icon: { Color.clear.frame(width: 20, height: 20) }
      .labelStyle(DSFeatureLabelStyle())
      .environment(\.dynamicTypeSize, size)
  }
}

private struct Identified: View {
  @Environment(\.dynamicTypeSize) private var size
  @State private var identity = UUID()

  let log: IdentityLog

  var body: some View {
    let _ = log.identities.insert(identity)
    let _ = log.sizes.insert(size)
    Color.clear.frame(width: 20, height: 20)
  }
}
