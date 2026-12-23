import DSUIKit
import SwiftUI

struct MessageShowcase: View {
  @State private var presentedMessage: MessageSample?

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .showcaseExample) {
        ForEach(MessageSample.allCases) { sample in
          Button(sample.name) {
            presentedMessage = sample
          }
          .buttonStyle(.dsSecondary)
          .buttonSizing(.flexible)
        }
      }
    }
    .sheet(item: $presentedMessage) { sample in
      switch sample {
      case .welcome: WelcomeMessage()
      case .notifications: NotificationsMessage()
      }
    }
  }
}

private enum MessageSample: CaseIterable, Identifiable {
  case welcome
  case notifications

  var id: Self {
    self
  }

  var name: LocalizedStringResource {
    switch self {
    case .welcome: .messageSampleWelcome
    case .notifications: .messageSampleNotifications
    }
  }
}

private struct WelcomeMessage: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    #if os(watchOS)
    DSMessageView(title: .messageWelcomeTitle) {
      MessageSymbol(systemSymbol: .palette)
    } content: {
      WelcomeCards()
    } actions: {
      Button(.messageContinue) { dismiss() }
        .buttonStyle(.dsPrimary)
    }
    #else
    DSMessageView(title: .messageWelcomeTitle, onClose: { dismiss() }) {
      MessageSymbol(systemSymbol: .palette)
    } content: {
      WelcomeCards()
    }
    #endif
  }
}

private struct NotificationsMessage: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    DSMessageView(title: .messageNotificationsTitle, footnote: .messageFootnote) {
      MessageSymbol(systemSymbol: .notifications)
    } content: {
      DSFeatureRow(title: .messageTimeTitle, subtitle: .messageTimeSubtitle, systemSymbol: .time)
      DSFeatureRow(title: .messageQuietTitle, subtitle: .messageQuietSubtitle, systemSymbol: .quiet)
      DSFeatureRow(title: .messageChoiceTitle, subtitle: .messageChoiceSubtitle, systemSymbol: .choice)
    } actions: {
      Button(.messageContinue) { dismiss() }
        .buttonStyle(.dsPrimary)
      Button(.messageNotNow) { dismiss() }
        .buttonStyle(.dsSecondary)
    }
  }
}

private struct MessageSymbol: View {
  let systemSymbol: DSSystemSymbol

  var body: some View {
    Image(systemSymbol: systemSymbol)
      .font(.largeTitle)
      .imageScale(.large)
      .foregroundStyle(.dsAccent)
      .accessibilityHidden(true)
  }
}

private struct WelcomeCards: View {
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
    WelcomeCard(title: .messageShareTitle, systemSymbol: .share)
  }

  private var searchCard: some View {
    WelcomeCard(title: .messageSearchTitle, systemSymbol: .search)
  }

  private var themeCard: some View {
    WelcomeCard(title: .messageThemeTitle, systemSymbol: .theme)
  }

  private var favoritesCard: some View {
    WelcomeCard(title: .messageFavoritesTitle, systemSymbol: .heart)
  }
}

private struct WelcomeCard: View {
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
