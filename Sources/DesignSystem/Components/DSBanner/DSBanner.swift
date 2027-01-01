import SwiftUI

public struct DSBanner: View {
  private let message: LocalizedStringResource
  private let status: DSStatus
  private let statusLabel: LocalizedStringResource?
  private let systemSymbol: DSSystemSymbol
  private let buttonTitle: LocalizedStringResource?
  private let action: @MainActor () -> Void
  private let onDismiss: (@MainActor () -> Void)?

  @Environment(\.locale) private var locale
  @Environment(\.dsTheme) private var theme

  public init(
    _ message: LocalizedStringResource,
    status: DSStatus,
    statusLabel: LocalizedStringResource? = nil,
    systemSymbol: DSSystemSymbol? = nil,
    onDismiss: (@MainActor () -> Void)? = nil
  ) {
    self.init(
      message,
      status: status,
      statusLabel: statusLabel,
      systemSymbol: systemSymbol,
      buttonTitle: nil,
      action: {},
      onDismiss: onDismiss
    )
  }

  public init(
    _ message: LocalizedStringResource,
    status: DSStatus,
    statusLabel: LocalizedStringResource? = nil,
    systemSymbol: DSSystemSymbol? = nil,
    buttonTitle: LocalizedStringResource?,
    action: @escaping @MainActor () -> Void,
    onDismiss: (@MainActor () -> Void)? = nil
  ) {
    self.message = message
    self.status = status
    self.statusLabel = statusLabel
    self.systemSymbol = systemSymbol ?? status.systemSymbol
    self.buttonTitle = buttonTitle
    self.action = action
    self.onDismiss = onDismiss
  }

  public var body: some View {
    DSBannerLayout(isDismissible: onDismiss != nil, hasAction: buttonTitle != nil) {
      HStack(spacing: .spacingXXS) {
        Image(systemSymbol: systemSymbol)
          .foregroundStyle(status.bannerSymbol(in: theme.colors))
          .accessibilityLabel(statusLabel ?? "", isEnabled: statusLabel != nil)
          .accessibilityRemoveTraits(.isImage)
          .accessibilityHidden(statusLabel == nil)
        Text(message)
      }
      .multilineTextAlignment(.center)
      .accessibilityElement(children: .combine)
    } actionButton: {
      if let buttonTitle {
        Button(buttonTitle, action: action)
          #if os(visionOS)
          .buttonStyle(.dsGlass)
          .foregroundStyle(status.foreground)
          #else
          .buttonStyle(.dsGlass(tint: status.foreground))
          #endif
      }
    } dismissButton: {
      if let onDismiss {
        dismissButton(onDismiss)
      }
    }
    .dsBanner(status)
    #if os(tvOS)
    .focusSection()
    #endif
    .onChange(of: message, initial: true) {
      message.announce(after: statusLabel, in: locale)
    }
  }

  private func dismissButton(_ action: @escaping @MainActor () -> Void) -> some View {
    Button(role: .close, action: action)
      #if os(visionOS)
      .buttonStyle(.dsGlassIcon)
      .foregroundStyle(status.foreground)
      #else
      .buttonStyle(.dsGlassIcon(tint: status.foreground))
      #endif
  }
}

struct DSBannerLayout<Message: View, ActionButton: View, DismissButton: View>: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let isDismissible: Bool
  var hasAction = false
  @ViewBuilder let message: Message
  @ViewBuilder let actionButton: ActionButton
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
      content
        .padding(.horizontal, isDismissible ? .controlSizeS : .spacingS)
        .padding(.vertical, hasAction ? .spacingXS : 0)
        .frame(maxWidth: .infinity, minHeight: minHeight)
        .overlay(alignment: .trailing) {
          dismissButton
            .controlSize(.small)
            .padding(.trailing, .spacingXS)
        }
    }
  }

  private var content: some View {
    VStack(spacing: .spacingS) {
      message
      actionButton
    }
  }

  private var narrowBanner: some View {
    ViewThatFits(in: .horizontal) {
      HStack(spacing: .spacingXXS) {
        items
      }
      if hasAction, isDismissible {
        VStack(spacing: .spacingS) {
          message
            .frame(minWidth: 0, idealWidth: 0, maxWidth: .infinity)
          HStack(spacing: .spacingXS) {
            actionButton
            narrowDismissButton
          }
        }
      }
      VStack(spacing: hasAction ? .spacingS : .spacingXXS) {
        items
      }
    }
    .padding(.vertical, .spacingXXS)
    .scenePadding(.horizontal)
    .frame(maxWidth: .infinity, minHeight: minHeight)
  }

  @ViewBuilder
  private var items: some View {
    content
      .frame(maxWidth: .infinity)
    narrowDismissButton
  }

  private var narrowDismissButton: some View {
    dismissButton
      .controlSize(.regular)
      #if !os(tvOS)
      .frame(idealWidth: .controlSizeS, idealHeight: .controlSizeS)
      #endif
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
  static let offline = Self("wifi.slash")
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
      DSBanner("Changes saved", status: .success)
    }
  }
}

#Preview("Warning") {
  DSThemePreview {
    BannerPreviewScreen {
      DSBanner("Session about to expire", status: .warning)
    }
  }
}

#Preview("Error") {
  DSThemePreview {
    BannerPreviewScreen {
      DSBanner(
        "No connection",
        status: .error,
        systemSymbol: .offline
      ) {}
    }
  }
}

#Preview("Info") {
  DSThemePreview {
    BannerPreviewScreen {
      DSBanner("Version 2.0 available", status: .info, buttonTitle: "Update") {} onDismiss: {}
    }
  }
}
#endif
