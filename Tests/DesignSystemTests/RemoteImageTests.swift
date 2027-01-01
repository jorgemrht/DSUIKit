#if !os(watchOS)
@testable import DSUIKit
import Foundation
import ImageIO
import SwiftUI
import Testing
import UniformTypeIdentifiers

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

  @Test func `an image loads with the session the app sets for its images`() async throws {
    let session = photoSession()
    defer { session.invalidateAndCancel() }
    let frames = try await photoFrames(DSRemoteImage(url: photoURL(), session: nil).asyncImageURLSession(session))

    #expect(frames.image == CGRect(x: 0, y: 0, width: 300, height: 75))
  }

  @Test func `an image that fills takes the width it is given, not the one of the photo`() async throws {
    let session = photoSession()
    defer { session.invalidateAndCancel() }
    let image = try DSRemoteImage(url: photoURL(), contentMode: .fill, session: session).frame(height: 200)
    let frames = try await photoFrames(image)

    #expect(frames.image == CGRect(x: 0, y: 0, width: 300, height: 200))
    #expect(frames.sibling.width == 300)
  }

  @Test func `an image that fills keeps the proportions of the photo when only its width is known`() async throws {
    let session = photoSession()
    defer { session.invalidateAndCancel() }
    let frames = try await photoFrames(DSRemoteImage(url: photoURL(), contentMode: .fill, session: session))

    #expect(frames.image == CGRect(x: 0, y: 0, width: 300, height: 75))
  }

  @Test func `an image that fills takes its space before the photo arrives`() async throws {
    let session = pendingSession()
    defer { session.invalidateAndCancel() }
    let log = FrameLog()
    let image = try DSRemoteImage(url: photoURL(), contentMode: .fill, session: session).logsFrame("image", in: log)
    let window = HostWindow(HStack(spacing: 0) { image }.frame(height: 200))
    try await window.settle()

    #expect(log.frames["image"]?.size == CGSize(width: 300, height: 200))
  }

  #if os(macOS)
  @Test func `VoiceOver reads the label of a photo that is still loading`() async throws {
    let session = pendingSession()
    defer { session.invalidateAndCancel() }

    let role = try await role(of: "A beach", in: DSRemoteImage(
      url: photoURL(),
      accessibilityLabel: "A beach",
      session: session
    ), awaiting: [.progressIndicator, .busyIndicator])

    #expect([.progressIndicator, .busyIndicator].contains(role))
  }

  @Test func `VoiceOver reads the label of a photo that failed as text, not as an image`() async throws {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [OfflineProtocol.self]
    let session = URLSession(configuration: configuration)
    defer { session.invalidateAndCancel() }
    let url = try #require(URL(string: "https://\(OfflineProtocol.host)/label.png"))

    let role = try await role(of: "A beach", in: DSRemoteImage(
      url: url,
      failureSymbol: DSSystemSymbol("photo"),
      accessibilityLabel: "A beach",
      session: session
    ), awaiting: [.staticText])

    #expect(role == .staticText)
  }

  @Test func `VoiceOver reads the label of a photo that loads as an image`() async throws {
    let session = photoSession()
    defer { session.invalidateAndCancel() }

    let role = try await role(of: "A beach", in: DSRemoteImage(
      url: photoURL(),
      accessibilityLabel: "A beach",
      session: session
    ), awaiting: [.image])

    #expect(role == .image)
  }

  private func role(
    of label: String,
    in image: DSRemoteImage,
    awaiting expected: [NSAccessibility.Role]
  ) async throws -> NSAccessibility.Role {
    let window = HostWindow(image.environment(\.accessibilityEnabled, true))
    for _ in 0 ..< 100 where !expected.contains(where: { $0 == window.accessibleRole(of: label) }) {
      try await window.settle()
    }
    return try #require(window.accessibleRole(of: label))
  }
  #endif

  private func photoURL() throws -> URL {
    try #require(URL(string: "https://\(PhotoProtocol.host)/\(UUID().uuidString).png"))
  }

  private func photoSession() -> URLSession {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [PhotoProtocol.self]
    return URLSession(configuration: configuration)
  }

  private func pendingSession() -> URLSession {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [PendingProtocol.self]
    return URLSession(configuration: configuration)
  }

  private func photoFrames(_ image: some View) async throws -> (image: CGRect, sibling: CGRect) {
    let log = FrameLog()
    let window = HostWindow(ScrollView {
      VStack(spacing: 0) {
        image.logsFrame("image", in: log)
        Color.clear.frame(height: 1).logsFrame("sibling", in: log)
      }
    })
    for _ in 0 ..< 100 where log.frames["image"].map({ $0.height < 60 || $0.width < 200 }) ?? true {
      try await window.settle()
    }
    let image = try #require(log.frames["image"])
    let sibling = try #require(log.frames["sibling"])
    return (image.offsetBy(dx: -sibling.minX, dy: -image.minY), sibling)
  }

  private func expectFailure(_ image: DSRemoteImage) async throws {
    let symbol = HostWindow(
      Image(systemSymbol: DSSystemSymbol("photo"))
        .font(.largeTitle)
        .foregroundStyle(.dsLabel.secondary)
        .environment(\.colorScheme, .light)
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

private final class PhotoProtocol: URLProtocol {
  static let host = "photo.invalid"

  override static func canInit(with request: URLRequest) -> Bool {
    request.url?.host() == host
  }

  override static func canonicalRequest(for request: URLRequest) -> URLRequest {
    request
  }

  override func startLoading() {
    guard let url = request.url, let photo = Self.photo(width: 400, height: 100) else { return }
    let response = URLResponse(
      url: url,
      mimeType: "image/png",
      expectedContentLength: photo.count,
      textEncodingName: nil
    )
    client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
    client?.urlProtocol(self, didLoad: photo)
    client?.urlProtocolDidFinishLoading(self)
  }

  override func stopLoading() {}

  private static func photo(width: Int, height: Int) -> Data? {
    let context = CGContext(
      data: nil,
      width: width,
      height: height,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )
    context?.setFillColor(CGColor(red: 0, green: 1, blue: 0, alpha: 1))
    context?.fill(CGRect(x: 0, y: 0, width: width, height: height))
    let data = NSMutableData()
    guard
      let image = context?.makeImage(),
      let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil)
    else { return nil }
    CGImageDestinationAddImage(destination, image, nil)
    return CGImageDestinationFinalize(destination) ? data as Data : nil
  }
}

private final class PendingProtocol: URLProtocol {
  override static func canInit(with _: URLRequest) -> Bool {
    true
  }

  override static func canonicalRequest(for request: URLRequest) -> URLRequest {
    request
  }

  override func startLoading() {}

  override func stopLoading() {}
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
