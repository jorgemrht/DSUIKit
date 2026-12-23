#if !os(watchOS)
@testable import DSUIKit
import Foundation
import SwiftUI
import Testing

@MainActor
@Suite(.serialized)
struct RemoteImageTests {
  @Test func `an image that finds no connection shows its failure symbol`() async throws {
    #expect(URLProtocol.registerClass(OfflineProtocol.self))
    defer { URLProtocol.unregisterClass(OfflineProtocol.self) }
    let url = try #require(URL(string: "https://\(OfflineProtocol.host)/image.png"))
    try await expectFailure(DSRemoteImage(url: url, failureSymbol: DSSystemSymbol("photo")))
  }

  @Test func `an image loads with the session the app passes`() async throws {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [OfflineProtocol.self]
    let session = URLSession(configuration: configuration)
    defer { session.invalidateAndCancel() }
    let url = try #require(URL(string: "https://\(OfflineProtocol.host)/session.png"))
    try await expectFailure(DSRemoteImage(url: url, failureSymbol: DSSystemSymbol("photo"), session: session))
  }

  private func expectFailure(_ image: DSRemoteImage) async throws {
    let symbol = HostWindow(
      Image(systemSymbol: DSSystemSymbol("photo")).font(.largeTitle).foregroundStyle(.dsLabel.secondary).environment(\.colorScheme, .light)
    )
    let window = HostWindow(image.environment(\.colorScheme, .light))
    try await symbol.settle()
    let expected = try #require(symbol.pixels)
    for _ in 0 ..< 100 where window.pixels != expected {
      try await window.settle()
    }
    #expect(window.pixels == expected)
  }
}

private final class OfflineProtocol: URLProtocol {
  static let host = "offline.invalid"

  override static func canInit(with request: URLRequest) -> Bool {
    request.url?.host() == host
  }

  override static func canonicalRequest(for request: URLRequest) -> URLRequest {
    request
  }

  override func startLoading() {
    client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
  }

  override func stopLoading() {}
}
#endif
