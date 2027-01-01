#if os(macOS) || os(tvOS) || os(visionOS)
import SwiftUI

public struct DSWelcomeSplitView<Content: View>: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  @ScaledMetric(relativeTo: .body) private var highlightIconWidth = DSWelcomeSplitMetrics.highlightIconWidth

  @State private var size: CGSize = .zero

  private let icon: Image
  private let title: LocalizedStringResource
  private let subtitle: LocalizedStringResource
  private let highlights: [Label<Text, Image>]
  private let cardTitle: LocalizedStringResource
  private let cardSubtitle: LocalizedStringResource
  private let buttonTitle: LocalizedStringResource
  private let action: @MainActor () -> Void
  private let content: Content

  public init(
    icon: Image,
    title: LocalizedStringResource,
    subtitle: LocalizedStringResource,
    highlights: [Label<Text, Image>],
    cardTitle: LocalizedStringResource,
    cardSubtitle: LocalizedStringResource,
    buttonTitle: LocalizedStringResource,
    action: @escaping @MainActor () -> Void,
    @ViewBuilder content: () -> Content
  ) {
    self.icon = icon
    self.title = title
    self.subtitle = subtitle
    self.highlights = highlights
    self.cardTitle = cardTitle
    self.cardSubtitle = cardSubtitle
    self.buttonTitle = buttonTitle
    self.action = action
    self.content = content()
  }

  public var body: some View {
    ScrollView {
      columns
        .padding(DSWelcomeSplitMetrics.padding)
        .frame(maxWidth: .infinity, minHeight: size.height)
    }
    .scrollBounceBehavior(.basedOnSize)
    #if os(tvOS)
    .scrollClipDisabled()
    #endif
    .onGeometryChange(for: CGSize.self) { $0.size } action: { size = $0 }
    .frame(idealWidth: DSWelcomeSplitMetrics.idealSize.width, idealHeight: DSWelcomeSplitMetrics.idealSize.height)
    #if os(macOS)
    .presentationSizing(.fitted)
    #endif
    #if !os(visionOS)
    .background {
      DSWelcomeBackdrop()
        .ignoresSafeArea()
    }
    #endif
  }

  private var columns: some View {
    let layout = isStacked
      ? AnyLayout(VStackLayout(alignment: .leading, spacing: .spacingXL))
      : AnyLayout(HStackLayout(spacing: DSWelcomeSplitMetrics.columnSpacing))

    return layout {
      introduction
        .frame(
          maxWidth: isStacked ? DSWelcomeSplitMetrics.cardWidth : DSWelcomeSplitMetrics.introductionWidth,
          alignment: .leading
        )
        .accessibilityElement(children: .contain)
        .accessibilitySortPriority(1)
      card
        .frame(maxWidth: DSWelcomeSplitMetrics.cardWidth)
        .accessibilityElement(children: .contain)
    }
  }

  private var isStacked: Bool {
    #if os(tvOS)
    false
    #else
    dynamicTypeSize.isAccessibilitySize || (size.width > 0 && size.width < DSWelcomeSplitMetrics.minimumWidth)
    #endif
  }

  private var introduction: some View {
    VStack(alignment: .leading, spacing: .spacingM) {
      icon
        .resizable()
        .scaledToFit()
        .frame(width: DSWelcomeView.iconSize, height: DSWelcomeView.iconSize)
        .foregroundStyle(.dsAccent)
        .accessibilityIgnoresInvertColors()
        .accessibilityHidden(true)
      Text(title)
        .font(DSWelcomeSplitMetrics.titleFont.bold())
        .foregroundStyle(.dsLabel)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityAddTraits(.isHeader)
      Text(subtitle)
        .font(DSWelcomeSplitMetrics.subtitleFont)
        .foregroundStyle(.dsLabel.secondary)
        .fixedSize(horizontal: false, vertical: true)
      ViewThatFits(in: .horizontal) {
        HStack(alignment: .firstTextBaseline, spacing: .spacingM) {
          highlightLabels
        }
        VStack(alignment: .leading, spacing: .spacingXS) {
          highlightLabels
        }
      }
      .font(.body.weight(.semibold))
      .foregroundStyle(.dsLabel.secondary)
      #if os(visionOS)
      .labelStyle(.ds(iconTint: .dsLabel))
      #else
      .labelStyle(.ds(iconTint: .dsAccent))
      #endif
      .labelReservedIconWidth(highlightIconWidth)
    }
  }

  private var highlightLabels: some View {
    ForEach(highlights.enumerated(), id: \.offset) { _, highlight in
      highlight
    }
  }

  private var card: some View {
    VStack(alignment: .leading, spacing: DSWelcomeSplitMetrics.cardSpacing) {
      Text(cardTitle)
        .font(DSWelcomeSplitMetrics.cardTitleFont.bold())
        .foregroundStyle(.dsLabel)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityAddTraits(.isHeader)
      Text(cardSubtitle)
        .foregroundStyle(.dsLabel.secondary)
        .fixedSize(horizontal: false, vertical: true)
      VStack(alignment: .leading, spacing: DSWelcomeSplitMetrics.contentSpacing) {
        content
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      Button(buttonTitle, action: action)
        .buttonStyle(.dsPrimary)
        .controlSize(.large)
        #if !os(tvOS)
        .keyboardShortcut(.defaultAction)
        #endif
        .frame(maxWidth: .infinity, alignment: .trailing)
        #if os(tvOS)
        .focusSection()
        #endif
    }
    .dsCard(.shadow, padding: DSWelcomeSplitMetrics.cardPadding)
  }
}

#if !os(visionOS)
private struct DSWelcomeBackdrop: View {
  var body: some View {
    Rectangle()
      .fill(.dsGroupedBackground)
      .overlay {
        Rectangle()
          .fill(.dsAccent.opacity(0.18))
          .mask {
            ZStack {
              halo(at: UnitPoint(x: 0.2, y: 0.05))
              halo(at: UnitPoint(x: 0.85, y: 0.95))
            }
          }
      }
      .accessibilityHidden(true)
  }

  private func halo(at center: UnitPoint) -> some View {
    RadialGradient(
      colors: [1, 0.84, 0.5, 0.16, 0].map { .black.opacity($0) },
      center: center,
      startRadius: 0,
      endRadius: DSWelcomeSplitMetrics.haloRadius
    )
  }
}
#endif

@MainActor
private enum DSWelcomeSplitMetrics {
  #if os(tvOS)
  static let introductionWidth: CGFloat = 800
  static let cardWidth: CGFloat = 800
  static let minimumWidth: CGFloat = 0
  static let idealSize = CGSize(width: 1920, height: 1080)
  static let padding: CGFloat = 0
  static let cardPadding: CGFloat = .spacingXL
  static let cardSpacing: CGFloat = .spacingM
  static let contentSpacing: CGFloat = .spacingS
  static let haloRadius: CGFloat = 900
  static let highlightIconWidth: CGFloat = 44
  static let titleFont = Font.title
  static let subtitleFont = Font.body
  static let cardTitleFont = Font.title3
  #elseif os(visionOS)
  static let introductionWidth: CGFloat = 520
  static let cardWidth: CGFloat = 480
  static let minimumWidth: CGFloat = 960
  static let idealSize = CGSize(width: 1280, height: 720)
  static let padding: CGFloat = .spacingXXL
  static let cardPadding: CGFloat = .spacingM
  static let cardSpacing: CGFloat = .spacingS
  static let contentSpacing: CGFloat = .spacingXXS
  static let highlightIconWidth: CGFloat = 26
  static let titleFont = Font.largeTitle.scaled(by: 1.25)
  static let subtitleFont = Font.title3
  static let cardTitleFont = Font.title
  #else
  static let introductionWidth: CGFloat = 480
  static let cardWidth: CGFloat = 400
  static let minimumWidth: CGFloat = 860
  static let idealSize = CGSize(width: 1120, height: 640)
  static let padding: CGFloat = .spacingXXL
  static let cardPadding: CGFloat = .spacingM
  static let cardSpacing: CGFloat = .spacingS
  static let contentSpacing: CGFloat = .spacingXXS
  static let haloRadius: CGFloat = 460
  static let highlightIconWidth: CGFloat = 20
  static let titleFont = Font.largeTitle.scaled(by: 1.25)
  static let subtitleFont = Font.title3.scaled(by: 1.25)
  static let cardTitleFont = Font.title
  #endif
  static let columnSpacing: CGFloat = .spacingXXL * 2
}

#if DEBUG
private extension DSSystemSymbol {
  static let gift = Self("app.gift.fill")
  static let chart = Self("chart.xyaxis.line")
  static let bell = Self("bell.badge")
  static let lock = Self("lock.shield")
}

#Preview("Two columns", traits: .fixedLayout(width: 1120, height: 640)) {
  DSThemePreview {
    DSWelcomeSplitView(
      icon: Image(systemSymbol: .gift),
      title: "Welcome to the app",
      subtitle: "See how you use your tools in one place, and never reach a limit by surprise.",
      highlights: [
        Label("Live usage", systemSymbol: .chart),
        Label("Alerts", systemSymbol: .bell),
        Label("On your device", systemSymbol: .lock)
      ],
      cardTitle: "Connect your tools",
      cardSubtitle: "Connect at least one to start. You can add the rest later.",
      buttonTitle: "Continue",
      action: {}
    ) {
      ForEach(["First", "Second", "Third"], id: \.self) { name in
        Text(verbatim: name)
          .frame(maxWidth: .infinity, alignment: .leading)
          .dsCard(padding: .spacingXS, appearance: .tinted(.dsFill.tertiary))
      }
    }
  }
}
#endif
#endif
