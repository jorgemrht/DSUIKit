import SwiftUI

public struct DSWelcomeView<Header: View, Features: View, Actions: View>: View {
  /// With less room than this above fixed buttons, they scroll with the rest.
  @ScaledMetric private var minimumScrollHeight = 120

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
    ViewThatFits(in: .vertical) {
      page
      #if !os(watchOS)
      VStack(spacing: .spacingM) {
        // The margin is inside: the scroll view would cut a wide symbol, which extends past its column.
        ScrollView {
          information
            .padding(.horizontal, .spacingXL)
        }
        .frame(minHeight: minimumScrollHeight, idealHeight: minimumScrollHeight)
        buttons
          .padding(.horizontal, .spacingXL)
      }
      .padding(.vertical, .spacingXL)
      #endif
      ScrollView {
        page
      }
    }
    .frame(maxWidth: 480)
    .dsKeepsClearOfFold()
  }

  private var page: some View {
    VStack(spacing: .spacingM) {
      information
      buttons
    }
    #if os(watchOS)
    .scenePadding(.horizontal)
    #else
    .padding(.spacingXL)
    #endif
  }

  private var buttons: some View {
    Group {
      #if os(watchOS)
      VStack(spacing: .spacingXS) {
        actions
      }
      .buttonSizing(.flexible)
      #else
      ViewThatFits(in: .horizontal) {
        HStack(spacing: .spacingXS) {
          actions
        }
        VStack(spacing: .spacingXS) {
          actions
        }
      }
      #endif
    }
    .controlSize(.large)
    .fixedSize(horizontal: false, vertical: true)
  }

  private var titleFont: Font {
    #if os(watchOS)
    .title3
    #else
    .largeTitle
    #endif
  }

  private var information: some View {
    VStack(spacing: .spacingM) {
      VStack(spacing: .spacingXS) {
        header
        Text(title)
          .font(titleFont.bold())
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
