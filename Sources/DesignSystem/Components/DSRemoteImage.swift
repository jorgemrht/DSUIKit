import SwiftUI

public struct DSRemoteImage: View {
  private let url: URL
  private let contentMode: ContentMode
  private let failureSymbol: DSSystemSymbol?
  private let accessibilityLabel: LocalizedStringResource?
  private let session: URLSession

  public init(
    url: URL,
    contentMode: ContentMode = .fit,
    failureSymbol: DSSystemSymbol? = nil,
    accessibilityLabel: LocalizedStringResource? = nil,
    session: URLSession = .shared
  ) {
    self.url = url
    self.contentMode = contentMode
    self.failureSymbol = failureSymbol
    self.accessibilityLabel = accessibilityLabel
    self.session = session
  }

  public var body: some View {
    AsyncImage(url: url) { phase in
      switch phase {
      case let .success(image):
        image
          .resizable()
          .aspectRatio(contentMode: contentMode)
      case .failure:
        if let failureSymbol {
          Image(systemSymbol: failureSymbol)
            .font(.largeTitle)
            .foregroundStyle(.dsLabel.secondary)
        }
      case .empty:
        ProgressView()
      @unknown default:
        ProgressView()
      }
    }
    .asyncImageURLSession(session)
    .accessibilityElement(children: .ignore)
    .accessibilityHidden(accessibilityLabel == nil)
    .accessibilityLabel(accessibilityLabel ?? "", isEnabled: accessibilityLabel != nil)
    .accessibilityAddTraits(.isImage)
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
