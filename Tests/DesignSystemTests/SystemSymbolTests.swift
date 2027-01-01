@testable import DSUIKit
import Testing

struct SystemSymbolTests {
  @Test func `system symbols compare and hash by name`() {
    #expect(DSSystemSymbol("star") == .testStar)
    #expect(DSSystemSymbol(rawValue: "star") == .testStar)
    #expect(DSSystemSymbol.testStar != .testMoon)
    #expect(Set([DSSystemSymbol("star"), DSSystemSymbol(rawValue: "star")]).count == 1)
  }
}
