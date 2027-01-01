#if !os(watchOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct SkeletonLayoutTests {
  @Test func `a list keeps apple's margins when its skeleton finishes`() async throws {
    let apple = try await rowFrame { $0 }
    let finished = try await rowFrame { $0.dsSkeleton(false) }

    #expect(finished == apple)
  }

  @Test(arguments: [true, false])
  func `a skeleton keeps the background that goes under the bars`(isLoading: Bool) throws {
    let screen = Color.black.ignoresSafeArea().dsSkeleton(isLoading).safeAreaPadding(.vertical, 60)
    let drawn = try Rendering(screen, width: 200, height: 400)

    #expect(drawn.color(x: 0.5, y: 0.01)[3] > 60)
    #expect(drawn.color(x: 0.5, y: 0.99)[3] > 60)
  }

  private func rowFrame(_ modify: (AnyView) -> some View) async throws -> CGRect {
    let log = FrameLog()
    let list = List {
      Color.clear.frame(height: 40).logsFrame("row", in: log)
    }
    let window = HostWindow(modify(AnyView(list)), size: CGSize(width: 400, height: 400))
    try await window.settle()
    return try #require(log.frames["row"])
  }
}
#endif
