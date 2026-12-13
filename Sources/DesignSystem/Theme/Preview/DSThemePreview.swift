#if DEBUG
import SwiftUI

struct DSThemePreview<Content: View>: View {
  @ViewBuilder let content: Content

  var body: some View {
    VStack(spacing: 0) {
      themed("Default", theme: .default)
      themed("Custom", theme: .custom)
    }
  }

  private func themed(_ title: String, theme: DSTheme) -> some View {
    VStack(alignment: .leading, spacing: .spacingXXS) {
      Text(verbatim: title)
        .font(.caption)
        .foregroundStyle(.dsLabel.secondary)
      content
    }
    .padding(.spacingS)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(.dsBackground)
    .designSystemTheme(theme)
  }
}
#endif
