import SwiftUI

public struct DSRemoteImage: View {
  private let url: URL
  private let contentMode: ContentMode
  private let failureSymbol: DSSystemSymbol?
  private let accessibilityLabel: LocalizedStringResource?
  private let session: URLSession?

  public init(
    url: URL,
    contentMode: ContentMode = .fit,
    failureSymbol: DSSystemSymbol? = nil,
    accessibilityLabel: LocalizedStringResource? = nil,
    session: URLSession? = .shared
  ) {
    self.url = url
    self.contentMode = contentMode
    self.failureSymbol = failureSymbol
    self.accessibilityLabel = accessibilityLabel
    self.session = session
  }

  public var body: some View {
    let fillsSpace = contentMode == .fill

    AsyncImage(url: url) { phase in
      switch phase {
      case let .success(image):
        photo(image)
      case .failure:
        if let failureSymbol {
          Image(systemSymbol: failureSymbol)
            .font(.largeTitle)
            .foregroundStyle(.dsLabel.secondary)
            .accessibilityLabel(accessibilityLabel ?? "", isEnabled: accessibilityLabel != nil)
            .accessibilityRemoveTraits(.isImage)
            .accessibilityAddTraits(.isStaticText)
        }
      case .empty:
        progress
      @unknown default:
        progress
      }
    }
    .modifier(DSImageSession(session: session))
    .frame(
      minWidth: fillsSpace ? 0 : nil,
      maxWidth: fillsSpace ? .infinity : nil,
      minHeight: fillsSpace ? 0 : nil,
      maxHeight: fillsSpace ? .infinity : nil
    )
    .clipped()
    .contentShape(.rect)
    .accessibilityHidden(accessibilityLabel == nil)
  }

  private var progress: some View {
    ProgressView()
      .accessibilityLabel(accessibilityLabel ?? "", isEnabled: accessibilityLabel != nil)
  }

  private func photo(_ image: Image) -> some View {
    image
      .resizable()
      .aspectRatio(contentMode: contentMode)
      .accessibilityIgnoresInvertColors()
      .accessibilityLabel(accessibilityLabel ?? "", isEnabled: accessibilityLabel != nil)
  }
}

private struct DSImageSession: ViewModifier {
  let session: URLSession?

  func body(content: Content) -> some View {
    if let session {
      content.asyncImageURLSession(session)
    } else {
      content
    }
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let photo = Self("photo")
}

#Preview {
  DSThemePreview {
    if let url = URL(string: "https://example.com/missing.png") {
      DSRemoteImage(
        url: url,
        failureSymbol: .photo,
        accessibilityLabel: "Image"
      )
      .frame(width: 120, height: 120)
      .background(.dsBackground.secondary)
    }
  }
}
#endif
