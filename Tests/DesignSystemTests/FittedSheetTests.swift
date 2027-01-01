@testable import DSUIKit
import SwiftUI
import Testing

struct FittedSheetTests {
  @Test func `a sheet rests halfway until its content has a height`() {
    let fit = DSSheetFit()

    #expect(fit.detents == [.medium])
    #expect(fit.selection == .medium)
    #expect(fit.height == nil)
  }

  @Test func `a sheet opens at the height of its content`() {
    var fit = DSSheetFit()
    fit.measure(content: 300)

    #expect(fit.detents == [.height(300)])
    #expect(fit.selection == .height(300))
  }

  @Test func `the bar above the content adds to the height of the sheet`() {
    var fit = DSSheetFit()
    fit.measure(content: 300)
    fit.measure(bar: 56)
    fit.settle()

    #expect(fit.detents == [.height(356)])
    #expect(fit.selection == .height(356))
    #expect(fit.height == 356)
  }

  @Test(arguments: [500, 120] as [CGFloat])
  func `a sheet moves from the old height to the new one and then rests only there`(height: CGFloat) {
    var fit = DSSheetFit()
    fit.measure(content: 300)
    fit.measure(content: height)

    #expect(fit.detents == [.height(300), .height(height)])
    #expect(fit.selection == .height(height))

    fit.settle()

    #expect(fit.detents == [.height(height)])
    #expect(fit.selection == .height(height))
  }

  #if !os(watchOS)
  @MainActor
  @Test func `with no fixed height the view is as tall as its content`() async throws {
    let log = FrameLog()
    let window = HostWindow(
      Color.clear
        .frame(height: 320)
        .dsFittedSheet()
        .fixedSize(horizontal: false, vertical: true)
        .logsFrame("sheet", in: log),
      size: CGSize(width: 400, height: 900)
    )
    try await window.settle()

    #expect(log.frames["sheet"]?.height == 320)
  }

  @MainActor
  @Test func `content taller than the sheet keeps its height and scrolls`() async throws {
    let log = FrameLog()
    let window = HostWindow(
      Color.clear
        .frame(height: 900)
        .logsFrame("content", in: log)
        .dsFittedSheet()
        .logsFrame("sheet", in: log),
      size: CGSize(width: 400, height: 300)
    )
    try await window.settle()

    #expect(log.frames["content"]?.height == 900)
    #expect(log.frames["sheet"]?.height == 300)
  }
  #endif
}
