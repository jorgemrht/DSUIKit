import SwiftUI

public struct DSBanner: View {
  private let message: LocalizedStringResource
  private let systemSymbol: DSSystemSymbol?
  private let variant: DSBannerVariant
  private let onDismiss: (@MainActor () -> Void)?

  @Environment(\.locale) private var locale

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
    DSBannerLayout(isDismissible: onDismiss != nil) {
      HStack(spacing: .spacingXXS) {
        if let systemSymbol {
          Image(systemSymbol: systemSymbol)
            .foregroundStyle(variant.symbol)
            .accessibilityHidden(true)
        }
        Text(message)
      }
      .multilineTextAlignment(.center)
    } dismissButton: {
      if let onDismiss {
        dismissButton(onDismiss)
      }
    }
    .dsBanner(variant)
    .onChange(of: message, initial: true) {
      message.announce(in: locale)
    }
  }

  private func dismissButton(_ action: @escaping @MainActor () -> Void) -> some View {
    Button(role: .close, action: action)
      #if os(visionOS)
      .buttonStyle(.dsGlassIcon)
      .foregroundStyle(variant.foreground)
      #else
      .buttonStyle(.dsGlassIcon(tint: variant.foreground))
      #endif
  }
}

struct DSBannerLayout<Message: View, DismissButton: View>: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let isDismissible: Bool
  @ViewBuilder let message: Message
  @ViewBuilder let dismissButton: DismissButton

  var body: some View {
    if isNarrow {
      ViewThatFits(in: .vertical) {
        narrowBanner
        ScrollView {
          narrowBanner
        }
        .mask {
          Rectangle()
            .ignoresSafeArea(edges: .bottom)
        }
      }
    } else {
      message
        .padding(.horizontal, isDismissible ? .controlSizeS : .spacingS)
        .frame(maxWidth: .infinity, minHeight: minHeight)
        .overlay(alignment: .trailing) {
          dismissButton
            .controlSize(.small)
            .padding(.trailing, .spacingXS)
        }
    }
  }

  /// Without room to wrap the message beside the close button, the button goes under a message that does not fit there
  /// in one line, and a banner taller than the screen scrolls.
  private var narrowBanner: some View {
    ViewThatFits(in: .horizontal) {
      HStack(spacing: .spacingXXS) {
        items
      }
      VStack(spacing: .spacingXXS) {
        items
      }
    }
    .padding(.vertical, .spacingXXS)
    .scenePadding(.horizontal)
    .frame(maxWidth: .infinity, minHeight: minHeight)
  }

  @ViewBuilder
  private var items: some View {
    message
      .frame(maxWidth: .infinity)
    dismissButton
      .controlSize(.regular)
      .frame(idealWidth: .controlSizeS, idealHeight: .controlSizeS)
      .fixedSize()
  }

  private var isNarrow: Bool {
    #if os(watchOS)
    true
    #else
    dynamicTypeSize.isAccessibilitySize
    #endif
  }

  private var minHeight: CGFloat {
    isDismissible ? .controlSizeL : .controlSizeM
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
