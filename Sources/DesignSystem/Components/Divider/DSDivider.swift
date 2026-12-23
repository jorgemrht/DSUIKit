import SwiftUI

public struct DSDivider: View {
  @Environment(\.dsTheme) private var theme

  private let color: DSAppearanceColor

  public init(color: some ShapeStyle = .dsSeparator) {
    self.color = DSAppearanceColor(color)
  }

  public var body: some View {
    if isNative {
      Divider()
    } else {
      Divider()
        .hidden()
        .overlay(color, ignoresSafeAreaEdges: [])
    }
  }

  private var isNative: Bool {
    guard case .role(.separator) = color.value, case .system = theme.colors.separatorStyle else { return false }
    return color.opacity == 1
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
      DSDivider(color: .dsAccent)
    }
  }
}
#endif
