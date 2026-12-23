#if !os(watchOS)
@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct RequestedBorderTests {
  @Test func `an icon button without a border draws one when the person asks for it`() async throws {
    let button = DSIconButton("Search", systemSymbol: DSSystemSymbol("magnifyingglass")) {}
    let bordered = try await pixels(of: button, showsBorders: true)
    #expect(try await pixels(of: button, showsBorders: false) != bordered)
  }

  private func pixels(of content: some View, showsBorders: Bool) async throws -> Data {
    let window = HostWindow(content
      .frame(width: 100, height: 100)
      .environment(\.colorScheme, .light)
      .environment(\._accessibilityShowButtonShapes, showsBorders))
    try await window.settle()
    return try #require(window.pixels)
  }
}
#endif
