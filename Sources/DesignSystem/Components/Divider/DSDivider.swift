import SwiftUI

public struct DSDivider: View {
  @State private var isVertical = false

  private let color: DSAppearanceColor

  public init(color: some ShapeStyle = .dsSeparator) {
    self.color = DSAppearanceColor(color)
  }

  public var body: some View {
    Divider()
      .hidden()
      .onGeometryChange(for: Bool.self) { proxy in
        proxy.size.height > proxy.size.width
      } action: { isVertical in
        self.isVertical = isVertical
      }
      .frame(width: isVertical ? Self.thickness : nil, height: isVertical ? nil : Self.thickness)
      .background(color)
  }

  static let thickness: CGFloat = 1
}

#if DEBUG
#Preview("Dividers") {
  DSThemePreview {
    VStack(spacing: .spacingS) {
      Text(verbatim: "Above")
      DSDivider()
      HStack(spacing: .spacingS) {
        Text(verbatim: "Leading")
        DSDivider()
        Text(verbatim: "Trailing")
      }
      .fixedSize(horizontal: false, vertical: true)
    }
  }
}
#endif
