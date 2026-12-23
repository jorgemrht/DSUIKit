#if os(tvOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct WelcomeTests {
  @Test func `on apple tv the column of the welcome screen grows with the text`() throws {
    let standard = try columnWidth(.large)
    let largest = try columnWidth(.accessibility5)

    #expect(standard == 820 - .spacingXL * 2)
    #expect(largest > standard * 1.5)
  }

  private func columnWidth(_ size: DynamicTypeSize) throws -> CGFloat {
    let log = FrameLog()
    let screen = DSWelcomeView(title: "Welcome") {
      Color.clear.frame(height: 10).logsFrame("header", in: log)
    } actions: {
      Color.clear.frame(width: 10, height: 10)
    }
    .frame(width: 1740, height: 960)
    .environment(\.dynamicTypeSize, size)
    _ = try #require(ImageRenderer(content: screen).cgImage)
    return try #require(log.frames["header"]).width
  }
}
#endif
