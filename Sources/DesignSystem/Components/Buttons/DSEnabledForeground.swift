import SwiftUI

struct DSEnabledForeground<Style: ShapeStyle>: ViewModifier {
  @Environment(\.isEnabled) private var isEnabled
  #if os(macOS) || targetEnvironment(macCatalyst)
  @Environment(\.appearsActive) private var appearsActive
  #elseif os(tvOS)
  @Environment(\.isFocused) private var isFocused
  #endif

  let color: Style?
  let kind: DSButtonKind

  func body(content: Content) -> some View {
    content
      .dsRestoresEnvironment(color == nil || !isEnabled || losesColor)
      .foregroundStyle(color.map { AnyShapeStyle($0) } ?? AnyShapeStyle(.clear))
      .dsSavesEnvironment()
  }

  private var losesColor: Bool {
    #if os(macOS)
    !appearsActive
    #elseif targetEnvironment(macCatalyst)
    !appearsActive && (UIDevice.current.userInterfaceIdiom == .mac ? kind != .borderless : kind.isGlass)
    #elseif os(tvOS)
    isFocused
    #else
    false
    #endif
  }
}
