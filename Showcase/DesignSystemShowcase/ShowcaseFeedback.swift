import DSUIKit
import SwiftUI

struct BannersShowcase: View {
  @State private var status: DSStatus? = .error
  @State private var showsClose = true
  @State private var usesOwnSymbol = false
  @State private var showsAction = true

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .showcaseOptions) {
        ShowcaseCaption(.bannersAnchored)

        ShowcaseMenuPicker(title: .bannersTitleStyle, selection: $status) {
          Text(.bannersNone).tag(DSStatus?.none)
          ForEach(DSStatus.allCases, id: \.self) { status in
            Text(status.title).tag(DSStatus?.some(status))
          }
        }

        Toggle(isOn: $usesOwnSymbol) { Text(.bannersSymbol) }
          .toggleStyle(.dsSwitch)

        Toggle(isOn: $showsAction) { Text(.bannersAction) }
          .toggleStyle(.dsSwitch)

        Toggle(isOn: $showsClose) { Text(.bannersCloseButton) }
          .toggleStyle(.dsSwitch)
      }

      ShowcaseGroup(title: .bannersGroupCustomContent) {
        Label(.bannersMessageCustomContent, systemSymbol: .star)
          .labelStyle(.ds)
          .padding(.spacingS)
          .frame(maxWidth: .infinity)
          .dsBanner(.info)
      }
    }
    .safeAreaInset(edge: .bottom, spacing: 0) {
      if let status {
        banner(for: status)
      }
    }
  }

  private func banner(for status: DSStatus) -> some View {
    DSBanner(
      message(for: status),
      status: status,
      statusLabel: status.title,
      systemSymbol: usesOwnSymbol ? symbol(for: status) : nil,
      buttonTitle: showsAction ? buttonTitle(for: status) : nil,
      action: { self.status = nil },
      onDismiss: showsClose ? { @MainActor in self.status = nil } : nil
    )
  }

  private func message(for status: DSStatus) -> LocalizedStringResource {
    switch status {
    case .success: .bannersMessageChangesSaved
    case .warning: .bannersMessageSessionExpiring
    case .error: .bannersMessageNoConnection
    case .info: .bannersMessageVersionAvailable(version: ShowcaseSample.appVersion)
    }
  }

  private func buttonTitle(for status: DSStatus) -> LocalizedStringResource {
    switch status {
    case .success: .bannersActionUndo
    case .warning: .bannersActionStay
    case .error: .loadMoreRetry
    case .info: .appUpdateUpdate
    }
  }

  private func symbol(for status: DSStatus) -> DSSystemSymbol {
    switch status {
    case .success: .heart
    case .warning: .time
    case .error: .offline
    case .info: .update
    }
  }
}

struct LoadingShowcase: View {
  @State private var showsLoading = false
  @State private var showsLoadingWithMessage = false

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .showcaseOptions) {
        Toggle(isOn: $showsLoading) { Text(.loadingToggle) }
          .toggleStyle(.dsSwitch)
        Toggle(isOn: $showsLoadingWithMessage) { Text(.loadingToggleWithMessage) }
          .toggleStyle(.dsSwitch)
      }

      ShowcaseGroup(title: .showcaseExample) {
        Text(.loadingScreenContent)
          .frame(maxWidth: .infinity, minHeight: 240)
          .dsCard()
          .dsLoading(
            showsLoading || showsLoadingWithMessage,
            message: showsLoadingWithMessage ? .loadingMessage : nil,
            in: .rect(cornerRadius: .cornerRadiusL)
          )
      }
    }
  }
}

struct ProgressShowcase: View {
  @State private var fraction = 0.6

  var body: some View {
    ShowcasePage {
      #if !os(tvOS)
      ShowcaseGroup(title: .showcaseOptions) {
        Slider(value: $fraction, in: 0 ... 1) {
          Text(.progressSlider)
        }
      }
      #endif

      ShowcaseGroup(title: .progressGroupLinear) {
        ProgressView(value: fraction) { Text(.progressUploading) } currentValueLabel: {
          Text(fraction, format: .percent.precision(.fractionLength(0)))
        }
        .progressViewStyle(.linear)
        .tint(.dsAccent)
      }

      ShowcaseGroup(title: .progressGroupKeepsColor) {
        ShowcaseCaption(.progressKeepsColorCaption)
        ProgressView(value: fraction) { Text(.progressUploading) } currentValueLabel: {
          Text(fraction, format: .percent.precision(.fractionLength(0)))
        }
        .progressViewStyle(.dsLinear)
        ProgressView(value: fraction) { Text(.bannersWarning) }
          .progressViewStyle(.dsLinear(tint: .dsWarning))
        ProgressView(value: fraction) { Text(.bannersError) }
          .progressViewStyle(.dsLinear(tint: .dsError))
      }

      ShowcaseGroup(title: .progressGroupCircular) {
        ProgressView(value: fraction) { Text(.progressSyncing) } currentValueLabel: {
          Text(fraction, format: .percent.precision(.fractionLength(0)))
        }
        .progressViewStyle(.circular)
        .tint(.dsAccent)
      }

      ShowcaseGroup(title: .progressGroupIndeterminate) {
        ProgressView { Text(.progressLoading) }
          .progressViewStyle(.circular)
          .tint(.dsAccent)
        #if os(macOS)
        ProgressView()
          .progressViewStyle(.linear)
          .tint(.dsAccent)
        #endif
      }

      appearances
      controlSizes
    }
  }

  @ViewBuilder
  private var appearances: some View {
    ShowcaseGroup(title: .progressGroupTint) {
      ProgressView(value: fraction) { Text(.progressUploading) }
        .progressViewStyle(.linear)
        .tint(.dsSuccess)
      ShowcaseOptions(minimumWidth: .controlSizeXL * 2) {
        circularProgress(.progressSyncing)
          .tint(.dsSuccess)
        ShowcaseOption(title: .progressLoading) {
          ProgressView()
            .progressViewStyle(.circular)
            .accessibilityLabel(Text(.progressLoading))
        }
        .tint(.dsSuccess)
      }
    }
  }

  @ViewBuilder
  private var controlSizes: some View {
    ShowcaseGroup(title: .progressGroupControlSize) {
      ForEach(ShowcaseControlSize.allCases) { size in
        ProgressView(value: fraction) { Text(size.title) }
          .progressViewStyle(.linear)
          .tint(.dsAccent)
          .controlSize(size.controlSize)
      }
      ShowcaseOptions {
        ForEach(ShowcaseControlSize.allCases) { size in
          circularProgress(size.title)
            .tint(.dsAccent)
            .controlSize(size.controlSize)
        }
      }
    }
  }

  private func circularProgress(_ title: LocalizedStringResource) -> some View {
    ShowcaseOption(title: title) {
      ProgressView(value: fraction)
        .progressViewStyle(.circular)
        .accessibilityLabel(Text(title))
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
      ShowcaseGroup(title: .showcaseOptions) {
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
