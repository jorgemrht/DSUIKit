@testable import DSUIKit
import SwiftUI
import Testing

/// The fields have no text, whose edges can change between two renders. Only a tvOS or watchOS simulator can catch a
/// bordered field that draws nothing, and only macOS draws the shape of the border.
@MainActor
struct TextFieldBorderTests {
  #if os(tvOS) || os(watchOS)
  @Test func `a bordered field takes as much space as an automatic one`() throws {
    let automatic = try size(of: field.dsTextField(.automatic))
    let bordered = try size(of: field.dsTextField(.bordered))

    #expect(automatic.height > 30)
    #expect(bordered == automatic)
  }

  private func size(of content: some View) throws -> CGSize {
    let image = try #require(ImageRenderer(content: content.padding(1).frame(width: 160)).cgImage)
    return CGSize(width: image.width, height: image.height)
  }
  #elseif os(macOS)
  @Test(arguments: [DSTextFieldVariant.automatic, .bordered])
  func `a field follows its corner style`(variant: DSTextFieldVariant) throws {
    let system = try pixels(of: field.dsTextField(variant))
    let fixed = try pixels(of: field.dsTextField(variant, cornerStyle: .fixed(.cornerRadiusS)))
    let capsule = try pixels(of: field.dsTextField(variant, cornerStyle: .capsule))
    let inherited = try pixels(of: field.dsTextField(variant).dsCornerStyle(.capsule))

    #expect(fixed == system)
    #expect(capsule != system)
    #expect(inherited == capsule)
  }

  @Test func `a text area follows its corner style`() throws {
    let system = try pixels(of: DSTextArea(text: .constant(""), minLines: 2))
    let capsule = try pixels(of: DSTextArea(text: .constant(""), minLines: 2, cornerStyle: .capsule))

    #expect(capsule != system)
  }

  /// `ImageRenderer` does not draw an AppKit control.
  private func pixels(of content: some View) throws -> Data {
    let bounds = CGRect(x: 0, y: 0, width: 200, height: 80)
    let host = NSHostingView(rootView: content.padding().environment(\.colorScheme, .light))
    let window = NSWindow(contentRect: bounds, styleMask: .borderless, backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = host
    host.layoutSubtreeIfNeeded()
    let image = try #require(host.bitmapImageRepForCachingDisplay(in: bounds))
    host.cacheDisplay(in: bounds, to: image)
    return try #require(image.tiffRepresentation)
  }
  #endif

  private var field: some View {
    TextField(text: .constant("")) { Text(verbatim: "") }
  }
}
