import SwiftUI

public struct DSBanner: View {
  private let message: LocalizedStringResource
  private let systemSymbol: DSSystemSymbol?
  private let variant: DSBannerVariant
  private let onDismiss: (@MainActor () -> Void)?

  public init(
    _ message: LocalizedStringResource,
    variant: DSBannerVariant,
    systemSymbol: DSSystemSymbol? = nil,
    onDismiss: (@MainActor () -> Void)? = nil
  ) {
    self.message = message
    self.systemSymbol = systemSymbol
    self.variant = variant
    self.onDismiss = onDismiss
  }

  public var body: some View {
    HStack(spacing: .spacingXXS) {
      if let systemSymbol {
        Image(systemSymbol: systemSymbol)
          .foregroundStyle(variant.symbol)
          .accessibilityHidden(true)
      }
      Text(message)
    }
    .multilineTextAlignment(.center)
    .padding(.horizontal, isDismissible ? .controlSizeS : .spacingS)
    .frame(maxWidth: .infinity, minHeight: isDismissible ? .controlSizeL : .controlSizeM)
    .overlay(alignment: .trailing) {
      if let onDismiss {
        dismissButton(onDismiss)
          .padding(.trailing, .spacingXS)
      }
    }
    .dsBanner(variant)
  }

  private var isDismissible: Bool {
    onDismiss != nil
  }

  @ViewBuilder
  private func dismissButton(_ action: @escaping @MainActor () -> Void) -> some View {
    let button = Button(role: .close, action: action)
    #if os(visionOS)
    button.buttonStyle(.dsIcon(prominence: .plain, size: .small, appearance: .plain(variant.foreground)))
    #else
    button.buttonStyle(.dsGlassIcon(size: .small, appearance: .plain(variant.foreground)))
    #endif
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let success = Self("checkmark.circle")
  static let warning = Self("exclamationmark.triangle")
  static let offline = Self("wifi.slash")
  static let info = Self("info.circle")
}

private struct BannerPreviewScreen<Banner: View>: View {
  @ViewBuilder let banner: Banner

  var body: some View {
    Text(verbatim: "Screen content")
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .safeAreaInset(edge: .bottom, spacing: 0) {
        banner
      }
  }
}

#Preview("Success") {
  DSThemePreview {
    BannerPreviewScreen {
      DSBanner("Changes saved", variant: .success, systemSymbol: .success)
    }
  }
}

#Preview("Warning") {
  DSThemePreview {
    BannerPreviewScreen {
      DSBanner("Session about to expire", variant: .warning, systemSymbol: .warning)
    }
  }
}

#Preview("Error") {
  DSThemePreview {
    BannerPreviewScreen {
      DSBanner(
        "No connection",
        variant: .error,
        systemSymbol: .offline
      ) {}
    }
  }
}

#Preview("Info") {
  DSThemePreview {
    BannerPreviewScreen {
      DSBanner("Version 2.0 available", variant: .info, systemSymbol: .info)
    }
  }
}
#endif
