import SwiftUI

public struct DSWelcomeView<Header: View, Features: View, Actions: View>: View {
  private let title: LocalizedStringResource
  private let message: LocalizedStringResource?
  private let header: Header
  private let features: Features
  private let actions: Actions

  public init(
    title: LocalizedStringResource,
    message: LocalizedStringResource? = nil,
    @ViewBuilder header: () -> Header = { EmptyView() },
    @ViewBuilder features: () -> Features = { EmptyView() },
    @ViewBuilder actions: () -> Actions
  ) {
    self.title = title
    self.message = message
    self.header = header()
    self.features = features()
    self.actions = actions()
  }

  public var body: some View {
    VStack(spacing: .spacingM) {
      ViewThatFits(in: .vertical) {
        information
        ScrollView {
          information
        }
      }

      ViewThatFits(in: .horizontal) {
        HStack(spacing: .spacingXS) {
          actions
        }
        VStack(spacing: .spacingXS) {
          actions
        }
      }
      .controlSize(.large)
    }
    .padding(.spacingXL)
    .frame(maxWidth: 480)
    .dsKeepsClearOfFold()
  }

  private var information: some View {
    VStack(spacing: .spacingM) {
      VStack(spacing: .spacingXS) {
        header
        Text(title)
          .font(.largeTitle.bold())
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
          .accessibilityAddTraits(.isHeader)
      }

      Group(subviews: features) { subviews in
        if !subviews.isEmpty {
          VStack(alignment: .leading, spacing: .spacingM) {
            subviews
          }
        }
      }

      if let message {
        Text(message)
          .foregroundStyle(.dsLabel.secondary)
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let sparkles = Self("sparkles")
  static let bolt = Self("bolt")
  static let lock = Self("lock")
}

#Preview("Welcome") {
  DSThemePreview {
    DSWelcomeView(title: "Welcome", message: "You can change this later in Settings.") {
      Image(systemSymbol: .sparkles)
        .font(.largeTitle)
    } features: {
      DSFeatureRow(
        title: "Fast",
        detail: "Everything opens at once.",
        systemSymbol: .bolt
      )
      DSFeatureRow(
        title: "Private",
        detail: "Your data stays on this device.",
        systemSymbol: .lock
      )
    } actions: {
      Button {} label: { Text(verbatim: "Not now") }
        .buttonStyle(.dsGlass)
      Button {} label: { Text(verbatim: "Continue") }
        .buttonStyle(.dsGlassProminent)
    }
  }
}
#endif
