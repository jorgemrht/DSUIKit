import SwiftUI

public struct DSMessageView<Header: View, Content: View, Actions: View>: View {
  @ScaledMetric private var minimumScrollHeight = 120
  #if os(tvOS)
  @ScaledMetric private var readableWidth = 820
  #else
  private let readableWidth: CGFloat = 480
  #endif

  private let title: LocalizedStringResource
  private let footnote: LocalizedStringResource?
  private let maxWidth: CGFloat?
  private let onClose: (() -> Void)?
  private let header: Header
  private let content: Content
  private let actions: Actions

  public init(
    title: LocalizedStringResource,
    footnote: LocalizedStringResource? = nil,
    maxWidth: CGFloat? = nil,
    @ViewBuilder header: () -> Header = { EmptyView() },
    @ViewBuilder content: () -> Content = { EmptyView() },
    @ViewBuilder actions: () -> Actions
  ) {
    self.title = title
    self.footnote = footnote
    self.maxWidth = maxWidth
    onClose = nil
    self.header = header()
    self.content = content()
    self.actions = actions()
  }

  public var body: some View {
    VStack(spacing: 0) {
      #if !os(watchOS)
      if let onClose {
        Button(role: .close, action: onClose)
          .buttonStyle(.dsGlassIcon)
          .controlSize(.large)
          .padding([.horizontal, .top], .spacingS)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
      #endif
      column
        .frame(maxWidth: maxWidth ?? readableWidth)
        .dsKeepsClearOfFold()
    }
  }

  private var column: some View {
    ViewThatFits(in: .vertical) {
      page
      #if !os(watchOS)
      VStack(spacing: .spacingM) {
        ScrollView {
          information
            .padding([.horizontal, .top], .spacingXL)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(minHeight: minimumScrollHeight, idealHeight: minimumScrollHeight)
        buttons
          .padding([.horizontal, .bottom], .spacingXL)
      }
      #endif
      ScrollView {
        page
      }
      .scrollBounceBehavior(.basedOnSize)
    }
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
    Group(subviews: actions) { subviews in
      if !subviews.isEmpty {
        VStack(spacing: .spacingXS) {
          subviews
        }
        .buttonSizing(.flexible)
        .controlSize(.large)
        .frame(maxWidth: readableWidth - .spacingXL * 2)
        .fixedSize(horizontal: false, vertical: true)
      }
    }
  }

  private var titleFont: Font {
    #if os(watchOS)
    .title3
    #else
    .largeTitle
    #endif
  }

  private var information: some View {
    VStack(spacing: 0) {
      VStack(spacing: .spacingS) {
        header
        Text(title)
          .font(titleFont.bold())
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
          .accessibilityAddTraits(.isHeader)
      }

      Spacer(minLength: Self.sectionSpacing)

      Group(subviews: content) { subviews in
        if !subviews.isEmpty {
          VStack(alignment: .leading, spacing: Self.sectionSpacing) {
            subviews
          }

          Spacer(minLength: Self.sectionSpacing)
        }
      }

      if let footnote {
        Text(footnote)
          .font(.footnote)
          .foregroundStyle(.dsLabel.secondary)
          .multilineTextAlignment(.center)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
  }

  private static var sectionSpacing: CGFloat {
    #if os(watchOS)
    .spacingS
    #else
    .spacingL
    #endif
  }
}

#if !os(watchOS)
public extension DSMessageView where Actions == EmptyView {
  init(
    title: LocalizedStringResource,
    footnote: LocalizedStringResource? = nil,
    maxWidth: CGFloat? = nil,
    onClose: @escaping () -> Void,
    @ViewBuilder header: () -> Header = { EmptyView() },
    @ViewBuilder content: () -> Content = { EmptyView() }
  ) {
    self.title = title
    self.footnote = footnote
    self.maxWidth = maxWidth
    self.onClose = onClose
    self.header = header()
    self.content = content()
    actions = EmptyView()
  }
}
#endif

#if DEBUG
private extension DSSystemSymbol {
  static let sparkles = Self("sparkles")
  static let bolt = Self("bolt")
  static let lock = Self("lock")
  static let bell = Self("bell.badge.fill")
  static let clock = Self("clock")
  static let moon = Self("moon")
  static let slider = Self("slider.horizontal.3")
}

#if !os(watchOS)
#Preview("Welcome") {
  DSThemePreview {
    DSMessageView(title: "Welcome", onClose: {}) {
      Image(systemSymbol: .sparkles)
        .font(.largeTitle)
        .foregroundStyle(.dsAccent)
    } content: {
      HStack(spacing: .spacingS) {
        Label { Text(verbatim: "Fast") } icon: { Image(systemSymbol: .bolt) }
          .frame(maxWidth: .infinity)
          .dsCard(padding: .spacingS)
        Label { Text(verbatim: "Private") } icon: { Image(systemSymbol: .lock) }
          .frame(maxWidth: .infinity)
          .dsCard(padding: .spacingS)
      }
    }
  }
}
#endif

#Preview("Notifications") {
  DSThemePreview {
    DSMessageView(title: "Turn on notifications", footnote: "You can change this later in Settings.") {
      Image(systemSymbol: .bell)
        .font(.largeTitle)
        .foregroundStyle(.dsAccent)
    } content: {
      DSFeatureRow(title: "On time", subtitle: "Know at once when someone writes to you.", systemSymbol: .clock)
      DSFeatureRow(title: "Without noise", subtitle: "You only get what matters to you.", systemSymbol: .moon)
      DSFeatureRow(title: "You choose", subtitle: "Pick the notifications you want to get.", systemSymbol: .slider)
    } actions: {
      Button {} label: { Text(verbatim: "Continue") }
        .buttonStyle(.dsPrimary)
      Button {} label: { Text(verbatim: "Not now") }
        .buttonStyle(.dsSecondary)
    }
  }
}
#endif
