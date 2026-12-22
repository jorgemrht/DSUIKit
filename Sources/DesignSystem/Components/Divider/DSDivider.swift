import SwiftUI

public struct DSDivider: View {
  private let color: DSAppearanceColor

  public init(color: some ShapeStyle = .dsSeparator) {
    self.color = DSAppearanceColor(color)
  }

  public var body: some View {
    Divider()
      .opacity(0)
      .overlay(color, ignoresSafeAreaEdges: [])
  }
}

#if DEBUG
#Preview("Dividers") {
  DSThemePreview {
    VStack(spacing: .spacingS) {
      DSDivider()
      HStack {
        DSDivider()
      }
      .frame(height: .controlSizeS)
    }
  }
}
#endif
