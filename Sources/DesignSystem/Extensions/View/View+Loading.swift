import SwiftUI

public extension View {
  func dsLoading(
    _ isLoading: Bool,
    message: LocalizedStringResource? = nil,
    in shape: some Shape = Rectangle()
  ) -> some View {
    modifier(DSLoadingModifier(isLoading: isLoading, message: message, shape: shape))
  }
}

private struct DSLoadingModifier<Veil: Shape>: ViewModifier {
  let isLoading: Bool
  let message: LocalizedStringResource?
  let shape: Veil

  func body(content: Content) -> some View {
    content
      .disabled(isLoading)
      .accessibilityHidden(isLoading)
      .overlay {
        ZStack {
          if isLoading {
            ZStack {
              shape
                .fill(.dsDimming)
                .contentShape(shape)

              indicator
            }
            .transition(.opacity)
          }
        }
        .dsAnimation(.default, reduced: .easeInOut, value: isLoading)
      }
  }

  private var indicator: some View {
    #if os(watchOS)
    ViewThatFits(in: .horizontal) {
      progress.fixedSize()
      progress
    }
    .fixedSize(horizontal: false, vertical: true)
    .progressViewStyle(.circular)
    .dsCard(.shadow, padding: .spacingS)
    #else
    progress
      .progressViewStyle(.circular)
      .dsCard(.shadow)
    #endif
  }

  @ViewBuilder
  private var progress: some View {
    if let message {
      ProgressView {
        Text(message)
          #if os(watchOS)
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
          #endif
      }
    } else {
      ProgressView()
    }
  }
}

#if DEBUG
#Preview("Loading with message") {
  DSThemePreview {
    Text(verbatim: "Screen content")
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .dsLoading(true, message: "Loading…")
  }
}

#Preview("Loading on a card") {
  DSThemePreview {
    Text(verbatim: "Card content")
      .frame(maxWidth: .infinity, minHeight: 200)
      .dsCard()
      .dsLoading(true, in: .rect(cornerRadius: .cornerRadiusL))
  }
}

#Preview("Loading") {
  DSThemePreview {
    Text(verbatim: "Screen content")
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .dsLoading(true)
  }
}
#endif
