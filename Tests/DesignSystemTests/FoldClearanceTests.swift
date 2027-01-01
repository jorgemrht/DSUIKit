@testable import DSUIKit
import SwiftUI
import Testing

struct FoldClearanceTests {
  private static let expandedTitle = measure(minY: 321.5, viewHeight: 783)
  private static let collapsedTitle = measure(minY: 373.5, viewHeight: 835)

  @Test func `a large title that collapses does not change the space of the content`() throws {
    var clearance: FoldClearance?
    for _ in 0 ..< 10 {
      for measure in [Self.expandedTitle, Self.collapsedTitle] {
        clearance = FoldClearance(measure: measure, current: clearance)
        #expect(try #require(clearance).contentLength == 421.5)
      }
    }
  }

  @Test func `a move smaller than a point keeps the clearance`() throws {
    let first = Self.measure(minY: -26.90, viewHeight: 53.24)
    let second = Self.measure(minY: -26.79, viewHeight: 53.24)
    let clearance = try #require(FoldClearance(measure: first, current: nil))
    #expect(FoldClearance(measure: second, current: clearance) == clearance)
  }

  @Test func `a view that its margin pushes back into the fold settles without a margin`() throws {
    let naturalHeight: CGFloat = 700
    var clearance = FoldClearance(measure: Self.measure(minY: 238.5, viewHeight: naturalHeight), current: nil)
    var steps = 0
    while let current = clearance, !current.isAbandoned, steps < 100 {
      let measure = Self.measure(minY: 238.5 + current.margin, viewHeight: naturalHeight + current.margin)
      clearance = FoldClearance(measure: measure, current: current)
      steps += 1
    }
    let settled = try #require(clearance)
    #expect(settled.isAbandoned)
    #expect(FoldClearance(measure: Self.measure(minY: 238.5, viewHeight: naturalHeight), current: settled) == settled)
  }

  @Test func `the clearance ends with the fold`() {
    let clearance = FoldClearance(measure: Self.expandedTitle, current: nil)
    #expect(clearance != nil)
    #expect(FoldClearance(measure: nil, current: clearance) == nil)
  }

  @Test func `a fold in the other direction starts a new clearance`() throws {
    let book = FoldMeasure(
      divisionFrame: CGRect(x: 455.5, y: 0, width: 40, height: 669),
      viewSize: CGSize(width: 867, height: 640)
    )
    let clearance = try #require(FoldClearance(
      measure: book,
      current: FoldClearance(measure: Self.expandedTitle, current: nil)
    ))
    #expect(clearance.axis == .horizontal)
    #expect(clearance.margin == 495.5)
    #expect(clearance.contentLength == 371.5)
  }

  @MainActor
  @Test(arguments: [false, true])
  func `a view that ends at the fold keeps its content before it`(hugsContent: Bool) throws {
    let measure = FoldMeasure(
      divisionFrame: CGRect(x: 0, y: 455.5, width: 669, height: 13.5),
      viewSize: CGSize(width: 480, height: 469)
    )
    let layout = FoldClearanceLayout(clearance: FoldClearance(measure: measure, current: nil), hugsContent: hugsContent)
    let frames = try Self.frames(layout, height: 469) { Color.clear }

    #expect(frames.content == CGRect(x: 0, y: 0, width: 480, height: 455.5))
    #expect(frames.view == CGRect(x: 0, y: 0, width: 480, height: 469))
  }

  @MainActor
  @Test func `a view with little room after the fold keeps its content before it`() throws {
    let clearance = FoldClearance(measure: Self.measure(minY: 321.5, viewHeight: 440), current: nil)
    let frames = try Self.frames(FoldClearanceLayout(clearance: clearance), height: 440) { Color.clear }

    #expect(frames.content == CGRect(x: 0, y: 0, width: 480, height: 321.5))
  }

  @MainActor
  @Test func `a view with somewhat more room before the fold keeps its content after it`() throws {
    let clearance = FoldClearance(measure: Self.measure(minY: 373.5, viewHeight: 733), current: nil)
    let frames = try Self.frames(FoldClearanceLayout(clearance: clearance), height: 733) { Color.clear }

    #expect(frames.content == CGRect(x: 0, y: 413.5, width: 480, height: 319.5))
  }

  @MainActor
  @Test(arguments: [783, 835] as [CGFloat])
  func `the content gets the space after the fold and the view fills its container`(height: CGFloat) throws {
    let clearance = FoldClearance(measure: Self.expandedTitle, current: nil)
    #expect(try Self.sizes(clearance, height: height) == [
      CGSize(width: 480, height: 421.5),
      CGSize(width: 480, height: height)
    ])
  }

  @MainActor
  @Test func `with no fixed height the view grows by the margin`() throws {
    let clearance = FoldClearance(measure: Self.measure(minY: -20, viewHeight: 60), current: nil)
    #expect(try Self.sizes(clearance, height: nil) == [
      CGSize(width: 480, height: 60),
      CGSize(width: 480, height: 80)
    ])
  }

  @MainActor
  @Test func `with no fold the view keeps its size`() throws {
    #expect(try Self.sizes(nil, height: nil) == [CGSize(width: 480, height: 60), CGSize(width: 480, height: 60)])
  }

  @MainActor
  @Test func `a banner grows by the margin and does not fill its container`() throws {
    let clearance = FoldClearance(measure: Self.measure(minY: -20, viewHeight: 60), current: nil)
    #expect(try Self.bannerSizes(clearance, contentHeight: 60) == [
      CGSize(width: 480, height: 60),
      CGSize(width: 480, height: 80)
    ])
  }

  @MainActor
  @Test func `a banner whose content fills the container keeps filling it`() throws {
    let clearance = FoldClearance(measure: Self.expandedTitle, current: nil)
    #expect(try Self.bannerSizes(clearance, contentHeight: nil) == [
      CGSize(width: 480, height: 421.5),
      CGSize(width: 480, height: 783)
    ])
  }

  private static func measure(minY: CGFloat, viewHeight: CGFloat) -> FoldMeasure {
    FoldMeasure(
      divisionFrame: CGRect(x: -94.5, y: minY, width: 669, height: 40),
      viewSize: CGSize(width: 480, height: viewHeight)
    )
  }

  @MainActor
  private static func sizes(_ clearance: FoldClearance?, height: CGFloat?) throws -> [CGSize] {
    try sizes(FoldClearanceLayout(clearance: clearance), height: height) {
      Color.clear.frame(idealHeight: 60)
    }
  }

  @MainActor
  private static func bannerSizes(_ clearance: FoldClearance?, contentHeight: CGFloat?) throws -> [CGSize] {
    try sizes(FoldClearanceLayout(clearance: clearance, hugsContent: true), height: 783) {
      Color.clear.frame(height: contentHeight)
    }
  }

  @MainActor
  private static func frames(
    _ layout: FoldClearanceLayout,
    height: CGFloat,
    @ViewBuilder content: () -> some View
  ) throws -> (content: CGRect, view: CGRect) {
    let log = FrameLog()
    let view = layout {
      content().logsFrame("content", in: log)
    }
    .logsFrame("view", in: log)
    let renderer = ImageRenderer(content: view)
    renderer.proposedSize = ProposedViewSize(width: 480, height: height)
    _ = try #require(renderer.cgImage)
    return try (#require(log.frames["content"]), #require(log.frames["view"]))
  }

  @MainActor
  private static func sizes(
    _ layout: FoldClearanceLayout,
    height: CGFloat?,
    @ViewBuilder content: () -> some View
  ) throws -> [CGSize] {
    let log = SizeLog()
    let view = layout {
      content()
        .onGeometryChange(for: CGSize.self, of: \.size) { log.content = $0 }
    }
    .onGeometryChange(for: CGSize.self, of: \.size) { log.view = $0 }
    .fixedSize(horizontal: false, vertical: height == nil)
    let renderer = ImageRenderer(content: view)
    renderer.proposedSize = ProposedViewSize(width: 480, height: height)
    _ = try #require(renderer.cgImage)
    return [log.content, log.view]
  }
}

@MainActor
private final class SizeLog {
  var content = CGSize.zero
  var view = CGSize.zero
}
