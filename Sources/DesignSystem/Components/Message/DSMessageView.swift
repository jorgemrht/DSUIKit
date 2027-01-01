import SwiftUI

public struct DSMessageView<Header: View, Content: View, Actions: View>: View {
  @ScaledMetric private var minimumScrollHeight = 120
  #if os(tvOS)
  @ScaledMetric private var readableWidth = 1000
  #else
  private let readableWidth: CGFloat = 480
  #endif

  @State private var height: CGFloat = 0
  @State private var buttonsHeight: CGFloat = 0
  @State private var pageHeight: CGFloat?

  private let title: LocalizedStringResource
  private let subtitle: LocalizedStringResource?
  private let footnote: LocalizedStringResource?
  private let maxWidth: CGFloat?
  private let onClose: (() -> Void)?
  private let header: Header
  private let content: Content
  private let actions: Actions

  public init(
    title: LocalizedStringResource,
    subtitle: LocalizedStringResource? = nil,
    footnote: LocalizedStringResource? = nil,
    maxWidth: CGFloat? = nil,
    @ViewBuilder header: () -> Header = { EmptyView() },
    @ViewBuilder content: () -> Content = { EmptyView() },
    @ViewBuilder actions: () -> Actions
  ) {
    self.title = title
    self.subtitle = subtitle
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
          .frame(maxWidth: .infinity, alignment: .trailing)
      }
      #endif
      column
        .frame(maxWidth: maxWidth ?? readableWidth)
        .dsKeepsClearOfFold()
    }
  }

  private var column: some View {
    VStack(spacing: 0) {
      ScrollView {
        DSFillingLayout(minHeight: scrollHeight) {
          page
          Color.clear
            .accessibilityHidden(true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { pageHeight = $0 }
        }
      }
      .frame(idealHeight: pageHeight)
      .scrollBounceBehavior(.basedOnSize)
      if !scrollsButtons {
        buttonsSection
      }
    }
    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
  }

  private var page: some View {
    VStack(spacing: 0) {
      information
        .padding(Self.pageInsets)
      if scrollsButtons {
        buttonsSection
      }
    }
  }

  private var buttonsSection: some View {
    Group(subviews: actions.buttonSizing(.flexible).controlSize(.fullWidthButton)) { subviews in
      if !subviews.isEmpty {
        VStack(spacing: .spacingXS) {
          subviews
        }
        .frame(maxWidth: readableWidth - .spacingXL * 2)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, .spacingM)
        .padding(Self.buttonInsets)
      } else if footnote != nil {
        Color.clear
          .frame(width: 0, height: Self.buttonInsets.bottom)
          .accessibilityHidden(true)
      }
    }
    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { buttonsHeight = $0 }
  }

  private var scrollHeight: CGFloat {
    max(0, scrollsButtons ? height : height - buttonsHeight)
  }

  private var scrollsButtons: Bool {
    #if os(watchOS)
    true
    #else
    Actions.self == EmptyView.self || (buttonsHeight > 0 && height - buttonsHeight < minimumScrollHeight)
    #endif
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
        if let subtitle {
          Text(subtitle)
            .foregroundStyle(.dsLabel.secondary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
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

  private static var pageInsets: EdgeInsets {
    #if os(watchOS)
    EdgeInsets()
    #else
    EdgeInsets(top: .spacingXL, leading: .spacingXL, bottom: 0, trailing: .spacingXL)
    #endif
  }

  private static var buttonInsets: EdgeInsets {
    #if os(watchOS)
    EdgeInsets()
    #else
    EdgeInsets(top: 0, leading: .spacingXL, bottom: .spacingXL, trailing: .spacingXL)
    #endif
  }

  private static var sectionSpacing: CGFloat {
    #if os(watchOS)
    .spacingS
    #else
    .spacingL
    #endif
  }
}

private struct DSFillingLayout: Layout {
  let minHeight: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let size = pageSize(of: subviews, width: proposal.width)
    return CGSize(width: size.width, height: max(size.height, minHeight))
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    let height = pageSize(of: subviews, width: bounds.width).height
    subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
    subviews.last?.place(at: bounds.origin, proposal: ProposedViewSize(width: 0, height: height))
  }

  private func pageSize(of subviews: Subviews, width: CGFloat?) -> CGSize {
    subviews.first?.sizeThatFits(ProposedViewSize(width: width, height: nil)) ?? .zero
  }
}

#if !os(watchOS)
public extension DSMessageView where Actions == EmptyView {
  init(
    title: LocalizedStringResource,
    subtitle: LocalizedStringResource? = nil,
    footnote: LocalizedStringResource? = nil,
    maxWidth: CGFloat? = nil,
    onClose: @escaping () -> Void,
    @ViewBuilder header: () -> Header = { EmptyView() },
    @ViewBuilder content: () -> Content = { EmptyView() }
  ) {
    self.title = title
    self.subtitle = subtitle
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
#Preview("Close button") {
  DSThemePreview {
    DSMessageView(title: "Everything you can do", onClose: {}) {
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
    }
  }
}
#endif
