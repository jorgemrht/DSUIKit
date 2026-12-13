import SwiftUI

public extension View {
  func dsListBackgroundColor(_ color: some ShapeStyle) -> some View {
    #if os(tvOS)
    background(color)
    #else
    scrollContentBackground(.hidden)
      .background(color)
    #endif
  }
}

#if DEBUG
#Preview {
  DSThemePreview {
    Form {
      Section {
        Text(verbatim: "Primary surface")
          .foregroundStyle(.dsLabel)

        Text(verbatim: "Secondary surface")
          .foregroundStyle(.dsLabel.secondary)
      }
    }
    .dsListBackgroundColor(.dsGroupedBackground)
  }
}
#endif
