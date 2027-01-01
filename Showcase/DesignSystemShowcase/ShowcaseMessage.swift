import DSUIKit
import SwiftUI

struct MessageShowcase: View {
  @State private var presentedMessage: MessageSample?
  #if os(macOS) || os(tvOS) || os(visionOS)
  @State private var isShowingSplitWelcome = false
  #endif

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .messageGroupWelcome) {
        sampleButton(.welcome)
        #if os(macOS) || os(tvOS) || os(visionOS)
        Button(.messageSampleWelcomeSplit) {
          isShowingSplitWelcome = true
        }
        .buttonStyle(.dsSecondary)
        .buttonSizing(.flexible)
        #endif
      }
      ShowcaseGroup(title: .messageGroupPrompt) {
        sampleButton(.oneButton)
        sampleButton(.twoButtons)
        sampleButton(.ownView)
      }
      #if !os(watchOS)
      ShowcaseGroup(title: .messageGroupFree) {
        sampleButton(.closeButton)
      }
      #endif
    }
    .sheet(item: $presentedMessage) { sample in
      switch sample {
      case .welcome: WelcomeMessage()
      case .oneButton: OneButtonMessage()
      case .twoButtons: TwoButtonsMessage()
      case .ownView: OwnViewMessage()
      #if !os(watchOS)
      case .closeButton: CloseButtonMessage()
      #endif
      }
    }
    #if os(macOS)
    .sheet(isPresented: $isShowingSplitWelcome) { SplitWelcomeMessage() }
    #elseif os(tvOS) || os(visionOS)
    .fullScreenCover(isPresented: $isShowingSplitWelcome) { SplitWelcomeMessage() }
    #endif
  }

  private func sampleButton(_ sample: MessageSample) -> some View {
    Button(sample.name) {
      presentedMessage = sample
    }
    .buttonStyle(.dsSecondary)
    .buttonSizing(.flexible)
  }
}

private enum MessageSample: Identifiable {
  case welcome
  case oneButton
  case twoButtons
  case ownView
  #if !os(watchOS)
  case closeButton
  #endif

  var id: Self {
    self
  }

  var name: LocalizedStringResource {
    switch self {
    case .welcome: .messageSampleWelcome
    case .oneButton: .messageSampleOneButton
    case .twoButtons: .messageSampleTwoButtons
    case .ownView: .messageSampleOwnView
    #if !os(watchOS)
    case .closeButton: .messageSampleCloseButton
    #endif
    }
  }
}

private struct WelcomeMessage: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    DSWelcomeView(
      icon: .showcaseAppIcon,
      title: .messageWelcomeTitle,
      features: [
        DSFeatureRow(title: .messageShareTitle, subtitle: .messageShareSubtitle, systemSymbol: .share),
        DSFeatureRow(title: .messageSearchTitle, subtitle: .messageSearchSubtitle, systemSymbol: .search),
        DSFeatureRow(title: .messageThemeTitle, subtitle: .messageThemeSubtitle, systemSymbol: .theme)
      ],
      buttonTitle: .messageContinue
    ) { dismiss() }
  }
}

#if os(macOS) || os(tvOS) || os(visionOS)
private struct SplitWelcomeMessage: View {
  @Environment(\.dismiss) private var dismiss
  @State private var connectedServices: Set<SampleService> = [.photos]

  var body: some View {
    DSWelcomeSplitView(
      icon: .showcaseAppIcon,
      title: .messageWelcomeTitle,
      subtitle: .messageWelcomeSubtitle,
      highlights: [
        Label(.messageShareTitle, systemSymbol: .share),
        Label(.messageSearchTitle, systemSymbol: .search),
        Label(.messageThemeTitle, systemSymbol: .theme)
      ],
      cardTitle: .messageServicesTitle,
      cardSubtitle: .messageServicesSubtitle,
      buttonTitle: .messageContinue,
      action: { dismiss() }
    ) {
      ForEach(SampleService.allCases, id: \.self) { service in
        Toggle(isOn: $connectedServices.contains(service)) {
          Label(service.name, systemSymbol: service.systemSymbol)
        }
        .toggleStyle(.dsSwitch)
      }
    }
  }
}

private enum SampleService: CaseIterable {
  case photos
  case mail
  case favorites

  var name: LocalizedStringResource {
    switch self {
    case .photos: .messageServicesPhotos
    case .mail: .messageServicesMail
    case .favorites: .messageFavoritesTitle
    }
  }

  var systemSymbol: DSSystemSymbol {
    switch self {
    case .photos: .photo
    case .mail: .envelope
    case .favorites: .heart
    }
  }
}

private extension Binding where Value == Set<SampleService> {
  func contains(_ service: SampleService) -> Binding<Bool> {
    Binding<Bool> {
      wrappedValue.contains(service)
    } set: { isConnected in
      if isConnected {
        wrappedValue.insert(service)
      } else {
        wrappedValue.remove(service)
      }
    }
  }
}
#endif

private struct OneButtonMessage: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    DSPromptView(
      systemSymbol: .notifications,
      title: .messageNotificationsTitle,
      subtitle: .messageNotificationsSubtitle,
      buttonTitle: .messageContinue,
      action: { dismiss() }
    )
  }
}

private struct TwoButtonsMessage: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    DSPromptView(
      systemSymbol: .backup,
      title: .messageBackupTitle,
      subtitle: .messageBackupSubtitle,
      buttonTitle: .messageContinue,
      action: { dismiss() },
      secondaryButtonTitle: .messageNotNow,
      secondaryAction: { dismiss() }
    )
  }
}

private struct OwnViewMessage: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    DSPromptView(
      systemSymbol: .palette,
      title: .messageCustomTitle,
      buttonTitle: .messageContinue,
      action: { dismiss() },
      secondaryButtonTitle: .messageNotNow,
      secondaryAction: { dismiss() }
    ) {
      MessageCards()
    }
  }
}

#if !os(watchOS)
private struct CloseButtonMessage: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    DSMessageView(
      title: .messageNewsTitle,
      footnote: .messageFootnote,
      onClose: { dismiss() }
    ) {
      Image(systemSymbol: .star)
        .font(.largeTitle)
        .imageScale(.large)
        .foregroundStyle(.dsAccent)
        .accessibilityHidden(true)
    } content: {
      DSFeatureRow(title: .messageTimeTitle, subtitle: .messageTimeSubtitle, systemSymbol: .time)
      DSFeatureRow(title: .messageQuietTitle, subtitle: .messageQuietSubtitle, systemSymbol: .quiet)
      DSFeatureRow(title: .messageChoiceTitle, subtitle: .messageChoiceSubtitle, systemSymbol: .choice)
    }
  }
}
#endif

private struct MessageCards: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  var body: some View {
    if isStacked {
      VStack(spacing: .spacingS) {
        shareCard
        searchCard
        themeCard
        favoritesCard
      }
    } else {
      Grid(horizontalSpacing: .spacingS, verticalSpacing: .spacingS) {
        GridRow {
          shareCard
          searchCard
        }
        GridRow {
          themeCard
          favoritesCard
        }
      }
      .fixedSize(horizontal: false, vertical: true)
    }
  }

  private var isStacked: Bool {
    #if os(watchOS)
    true
    #else
    dynamicTypeSize.isAccessibilitySize
    #endif
  }

  private var shareCard: some View {
    MessageCard(title: .messageShareTitle, systemSymbol: .share)
  }

  private var searchCard: some View {
    MessageCard(title: .messageSearchTitle, systemSymbol: .search)
  }

  private var themeCard: some View {
    MessageCard(title: .messageThemeTitle, systemSymbol: .theme)
  }

  private var favoritesCard: some View {
    MessageCard(title: .messageFavoritesTitle, systemSymbol: .heart)
  }
}

private struct MessageCard: View {
  #if os(tvOS)
  @ScaledMetric(relativeTo: .title) private var symbolHeight = 96
  #else
  @ScaledMetric(relativeTo: .title) private var symbolHeight = 36
  #endif

  let title: LocalizedStringResource
  let systemSymbol: DSSystemSymbol

  var body: some View {
    VStack(spacing: .spacingXS) {
      Image(systemSymbol: systemSymbol)
        .font(.title)
        .foregroundStyle(.dsAccent)
        .frame(height: symbolHeight)
        .accessibilityHidden(true)
      Text(title)
        .font(.headline)
        .multilineTextAlignment(.center)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .dsCard(.bordered, padding: .spacingS)
  }
}

private extension Image {
  static let showcaseAppIcon = Image(size: CGSize(width: 512, height: 512)) { context in
    let bounds = CGRect(x: 0, y: 0, width: 512, height: 512)
    context.fill(
      RoundedRectangle(cornerRadius: 116, style: .continuous).path(in: bounds),
      with: .linearGradient(
        Gradient(colors: [.indigo, .blue]),
        startPoint: CGPoint(x: 256, y: 0),
        endPoint: CGPoint(x: 256, y: 512)
      )
    )
    var symbol = context.resolve(Image(systemSymbol: .palette))
    symbol.shading = .color(.white)
    let scale = 280 / max(symbol.size.width, symbol.size.height)
    let size = CGSize(width: symbol.size.width * scale, height: symbol.size.height * scale)
    context.draw(symbol, in: bounds.insetBy(dx: (512 - size.width) / 2, dy: (512 - size.height) / 2))
  }
}
