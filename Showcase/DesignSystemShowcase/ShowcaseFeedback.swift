import dsUIkit
import SwiftUI

struct BannersShowcase: View {
  @State private var style: DSBannerStyle? = .error
  @State private var showsClose = true

  var body: some View {
    ShowcasePage {
      Picker(.bannersTitleStyle, selection: $style) {
        Text(.bannersNone).tag(DSBannerStyle?.none)
        Text(.bannersSuccess).tag(DSBannerStyle?.some(.success))
        Text(.bannersWarning).tag(DSBannerStyle?.some(.warning))
        Text(.bannersError).tag(DSBannerStyle?.some(.error))
        Text(.bannersInfo).tag(DSBannerStyle?.some(.info))
      }
      .showcaseSegmentedPicker()

      Toggle(isOn: $showsClose) { Text(.bannersCloseButton) }

      Text(.bannersAnchored)
        .foregroundStyle(.dsLabel.secondary)
    }
    .safeAreaInset(edge: .bottom, spacing: 0) {
      if let style {
        banner(for: style)
      }
    }
  }

  private func banner(for style: DSBannerStyle) -> some View {
    DSBanner(
      message(for: style),
      systemSymbol: symbol(for: style),
      style: style,
      onDismiss: showsClose ? { @MainActor in self.style = nil } : nil
    )
  }

  private func message(for style: DSBannerStyle) -> LocalizedStringResource {
    switch style {
    case .success: .bannersMessageChangesSaved
    case .warning: .bannersMessageSessionExpiring
    case .error: .bannersMessageNoConnection
    case .info: .bannersMessageVersionAvailable(version: ShowcaseSample.appVersion)
    }
  }

  private func symbol(for style: DSBannerStyle) -> DSSystemSymbol {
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
        .background(.dsGroupedBackground.secondary, in: .rect(cornerRadius: .cornerRadiusL))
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
        ProgressView(value: fraction) { Text(.progressSyncing) }
          .progressViewStyle(.dsCircular)
      }

      ShowcaseGroup(title: .progressGroupIndeterminate) {
        ProgressView { Text(.progressLoading) }
          .progressViewStyle(.dsCircular)
        ProgressView()
          .progressViewStyle(.dsLinear)
      }

      #if !os(tvOS)
      Slider(value: $fraction, in: 0 ... 1) {
        Text(.progressSlider)
      }
      #endif
    }
  }
}

struct AppUpdateShowcase: View {
  @State private var update: DSAppUpdate?

  private let texts = DSUpdateAppTexts(
    title: .appUpdateTitle,
    message: .appUpdateMessage,
    updateButtonTitle: .appUpdateUpdate,
    dismissButtonTitle: .appUpdateNotNow
  )

  private static let storeURL = URL(string: "https://apps.apple.com")

  var body: some View {
    ShowcasePage {
      Button(.appUpdateShowOptional) {
        update = Self.storeURL.map { DSAppUpdate(force: false, url: $0) }
      }
      .buttonStyle(.dsBordered)
      .buttonSizing(.flexible)

      Button(.appUpdateShowForced) {
        update = Self.storeURL.map { DSAppUpdate(force: true, url: $0) }
      }
      .buttonStyle(.dsPrimary)
      .buttonSizing(.flexible)
    }
    .dsUpdateApp(
      appUpdate: update,
      texts: texts,
      systemSymbol: .update,
      openURLAction: { update = nil },
      dismissAction: { update = nil }
    )
  }
}
