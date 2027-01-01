#if !os(watchOS)
import SwiftUI

@MainActor
final class HostWindow {
  private let bounds: CGRect

  #if os(macOS)
  let window: NSWindow
  private let host: NSHostingView<AnyView>

  init(_ content: some View, size: CGSize = CGSize(width: 300, height: 300)) {
    bounds = CGRect(origin: .zero, size: size)
    window = NSWindow(contentRect: bounds, styleMask: .borderless, backing: .buffered, defer: false)
    host = NSHostingView(rootView: AnyView(content))
    window.isReleasedWhenClosed = false
    window.contentView = host
  }

  var pixels: Data? {
    guard let image = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return nil }
    host.cacheDisplay(in: host.bounds, to: image)
    return image.tiffRepresentation
  }

  func descendant<View: NSView>(_: View.Type, where isMatch: (View) -> Bool) -> View? {
    var pending: [NSView] = [host]
    while let view = pending.popLast() {
      if let match = view as? View, isMatch(match) { return match }
      pending.append(contentsOf: view.subviews.reversed())
    }
    return nil
  }

  func accessibleElement(_ role: NSAccessibility.Role) -> NSObject? {
    host.accessibilityChildren()?
      .compactMap { $0 as? NSObject }
      .first { $0.value(forKey: "accessibilityRole") as? NSAccessibility.Role == role }
  }

  func accessibleRole(of text: String) -> NSAccessibility.Role? {
    host.accessibilityChildren()?
      .compactMap { $0 as? NSObject }
      .first { element in
        ["accessibilityLabel", "accessibilityValue"].contains { element.value(forKey: $0) as? String == text }
      }?
      .value(forKey: "accessibilityRole") as? NSAccessibility.Role
  }

  func isHeading(_ text: String) -> Bool {
    accessibleRole(of: text)?.rawValue == "AXHeading"
  }

  var buttons: [String] {
    accessibleButtons.compactMap { $0.value(forKey: "accessibilityLabel") as? String }
  }

  func press(_ title: String) -> Bool {
    accessibleButtons
      .first { $0.value(forKey: "accessibilityLabel") as? String == title }?
      .perform(#selector(NSAccessibilityButton.accessibilityPerformPress)) != nil
  }

  var firstButtonFrame: CGRect? {
    accessibleButtons.first
      .flatMap { $0.value(forKey: "accessibilityFrame") as? CGRect }
      .map(window.convertFromScreen)
  }

  private var accessibleButtons: [NSObject] {
    (host.accessibilityChildren() ?? [])
      .compactMap { $0 as? NSObject }
      .filter { $0.value(forKey: "accessibilityRole") as? NSAccessibility.Role == .button }
  }
  #else
  private let window: UIWindow
  private let host: UIHostingController<AnyView>

  @diagnose(DeprecatedDeclaration, as: ignored, reason: "The test process has no window scene to pass.")
  init(_ content: some View, size: CGSize = CGSize(width: 300, height: 300)) {
    bounds = CGRect(origin: .zero, size: size)
    window = UIWindow(frame: bounds)
    host = UIHostingController(rootView: AnyView(content))
    host.safeAreaRegions = []
    window.rootViewController = host
    window.isHidden = false
  }

  #if os(iOS)
  func elevateInDark() {
    window.traitOverrides.userInterfaceStyle = .dark
    window.traitOverrides.userInterfaceLevel = .elevated
  }
  #endif

  var pixels: Data? {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(bounds: bounds, format: format).image { context in
      host.view.layer.render(in: context.cgContext)
    }
    .pngData()
  }

  func isHeading(_ text: String) -> Bool {
    accessibleElement(text)?.accessibilityTraits.contains(.header) ?? false
  }

  func accessibleElement(_ label: String) -> NSObject? {
    host.view.accessibilityElements?
      .compactMap { $0 as? NSObject }
      .first { $0.accessibilityLabel == label }
  }

  var buttons: [String] {
    accessibleButtons.compactMap(\.accessibilityLabel)
  }

  func press(_ title: String) -> Bool {
    accessibleButtons.first { $0.accessibilityLabel == title }?.accessibilityActivate() ?? false
  }

  var firstButtonFrame: CGRect? {
    accessibleButtons.first?.accessibilityFrame
  }

  private var accessibleButtons: [NSObject] {
    (host.view.accessibilityElements ?? [])
      .compactMap { $0 as? NSObject }
      .filter { $0.accessibilityTraits.contains(.button) }
  }

  func descendant<View: UIView>(_: View.Type) -> View? {
    var pending: [UIView] = [host.view]
    while let view = pending.popLast() {
      if let match = view as? View { return match }
      pending.append(contentsOf: view.subviews.reversed())
    }
    return nil
  }
  #endif

  func show(_ content: some View) {
    host.rootView = AnyView(content)
  }

  func settle() async throws {
    #if os(macOS)
    host.layoutSubtreeIfNeeded()
    #else
    host.view.setNeedsLayout()
    host.view.layoutIfNeeded()
    #endif
    try await Task.sleep(for: .milliseconds(50))
  }
}
#endif
