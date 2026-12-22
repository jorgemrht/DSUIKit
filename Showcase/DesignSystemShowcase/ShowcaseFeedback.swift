import DSUIKit
import SwiftUI

struct BannersShowcase: View {
  @State private var style: DSBannerVariant? = .error
  @State private var showsClose = true
  @State private var showsSymbol = true

  var body: some View {
    ShowcasePage {
      ShowcaseMenuPicker(title: .bannersTitleStyle, selection: $style) {
        Text(.bannersNone).tag(DSBannerVariant?.none)
        ForEach(DSBannerVariant.allCases, id: \.self) { variant in
          Text(variant.title).tag(DSBannerVariant?.some(variant))
        }
      }

      Toggle(isOn: $showsSymbol) { Text(.bannersSymbol) }

      Toggle(isOn: $showsClose) { Text(.bannersCloseButton) }

      Text(.bannersAnchored)
        .foregroundStyle(.dsLabel.secondary)

      ShowcaseGroup(title: .bannersGroupCustomContent) {
        Label(.bannersMessageCustomContent, systemSymbol: .star)
          .labelStyle(.ds)
          .padding(.spacingS)
          .frame(maxWidth: .infinity)
          .dsBanner(.info)
      }
    }
    .safeAreaInset(edge: .bottom, spacing: 0) {
      if let style {
        banner(for: style)
      }
    }
  }

  private func banner(for style: DSBannerVariant) -> some View {
    DSBanner(
      message(for: style),
      variant: style,
      systemSymbol: showsSymbol ? symbol(for: style) : nil,
      onDismiss: showsClose ? { @MainActor in self.style = nil } : nil
    )
  }

  private func message(for style: DSBannerVariant) -> LocalizedStringResource {
    switch style {
    case .success: .bannersMessageChangesSaved
    case .warning: .bannersMessageSessionExpiring
    case .error: .bannersMessageNoConnection
    case .info: .bannersMessageVersionAvailable(version: ShowcaseSample.appVersion)
    }
  }

  private func symbol(for style: DSBannerVariant) -> DSSystemSymbol {
    switch style {
    case .success: .success
    case .warning: .warning
    case .error: .offline
    case .info: .info
    }
  }
}

struct LoadingShowcase: View {
  @State private var showsLoading = false
  @State private var showsLoadingWithMessage = false

  var body: some View {
    ShowcasePage {
      Toggle(isOn: $showsLoading) { Text(.loadingToggle) }
      Toggle(isOn: $showsLoadingWithMessage) { Text(.loadingToggleWithMessage) }

      Text(.loadingScreenContent)
        .frame(maxWidth: .infinity, minHeight: 240)
        .dsCard()
        .dsLoading(showsLoading || showsLoadingWithMessage, message: showsLoadingWithMessage ? .loadingMessage : nil)
    }
  }
}

struct ProgressShowcase: View {
  @State private var fraction = 0.6

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .progressGroupLinear) {
        ProgressView(value: fraction) { Text(.progressUploading) } currentValueLabel: {
          Text(fraction, format: .percent.precision(.fractionLength(0)))
        }
        .progressViewStyle(.dsLinear)
      }

      ShowcaseGroup(title: .progressGroupCircular) {
        ProgressView(value: fraction) { Text(.progressSyncing) } currentValueLabel: {
          Text(fraction, format: .percent.precision(.fractionLength(0)))
        }
        .progressViewStyle(.dsCircular)
      }

      ShowcaseGroup(title: .progressGroupIndeterminate) {
        ProgressView { Text(.progressLoading) }
          .progressViewStyle(.dsCircular)
        ProgressView()
          .progressViewStyle(.dsLinear)
      }

      appearances
      controlSizes

      #if !os(tvOS)
      Slider(value: $fraction, in: 0 ... 1) {
        Text(.progressSlider)
      }
      #endif
    }
  }

  @ViewBuilder
  private var appearances: some View {
    ShowcaseGroup(title: .progressGroupTint) {
      ProgressView(value: fraction) { Text(.progressUploading) }
        .progressViewStyle(.dsLinear(tint: .dsSuccess))
      ShowcaseOptions {
        ProgressView(value: fraction) { Text(.progressSyncing) }
          .progressViewStyle(.dsCircular(tint: .dsSuccess))
        ProgressView { Text(.progressLoading) }
          .progressViewStyle(.dsCircular(tint: .dsSuccess))
      }
    }
  }

  @ViewBuilder
  private var controlSizes: some View {
    ShowcaseGroup(title: .progressGroupControlSize) {
      ForEach(ShowcaseControlSize.allCases) { size in
        ProgressView(value: fraction) { Text(size.title) }
          .progressViewStyle(.dsLinear)
          .controlSize(size.controlSize)
      }
      ShowcaseOptions {
        ForEach(ShowcaseControlSize.allCases) { size in
          ProgressView(value: fraction) { Text(size.title) }
            .progressViewStyle(.dsCircular)
            .controlSize(size.controlSize)
        }
      }
    }
  }
}

struct AppUpdateShowcase: View {
  @State private var update: DSAppUpdate?

  private let texts = DSAppUpdateTexts(
    title: .appUpdateTitle,
    message: .appUpdateMessage,
    updateButtonTitle: .appUpdateUpdate,
    dismissButtonTitle: .appUpdateNotNow
  )

  private static let storeURL = URL(string: "https://apps.apple.com")

  var body: some View {
    ShowcasePage {
      Button(.appUpdateShowOptional) {
        update = Self.storeURL.map { DSAppUpdate(isRequired: false, url: $0) }
      }
      .buttonStyle(.dsSecondary)
      .buttonSizing(.flexible)

      Button(.appUpdateShowForced) {
        update = Self.storeURL.map { DSAppUpdate(isRequired: true, url: $0) }
      }
      .buttonStyle(.dsPrimary)
      .buttonSizing(.flexible)
    }
    .dsAppUpdate(
      update,
      texts: texts,
      systemSymbol: .update,
      onUpdate: { update = nil },
      onDismiss: { update = nil }
    )
  }
}

struct WelcomeShowcase: View {
  var body: some View {
    DSWelcomeView(title: .welcomeTitle, message: .welcomeMessage) {
      Image(systemSymbol: .star)
        .font(.largeTitle)
        .foregroundStyle(.dsAccent)
        .accessibilityHidden(true)
    } features: {
      DSFeatureRow(title: .welcomeFeatureShareTitle, detail: .welcomeFeatureShareDetail, systemSymbol: .share)
      DSFeatureRow(title: .welcomeFeatureSearchTitle, detail: .welcomeFeatureSearchDetail, systemSymbol: .search)
    } actions: {
      Button(.welcomeNotNow) {}
        .buttonStyle(.dsGlass)
      Button(.welcomeContinue) {}
        .buttonStyle(.dsGlassProminent)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(.dsBackground)
  }
}
