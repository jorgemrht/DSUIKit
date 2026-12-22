import SwiftUI

public struct DSAppUpdateView: View {
  @Environment(\.openURL) private var openURL

  private let appUpdate: DSAppUpdate
  private let texts: DSAppUpdateTexts
  private let systemSymbol: DSSystemSymbol
  private let onUpdate: @MainActor () -> Void
  private let onDismiss: @MainActor () -> Void

  public init(
    appUpdate: DSAppUpdate,
    texts: DSAppUpdateTexts,
    systemSymbol: DSSystemSymbol,
    onUpdate: @escaping @MainActor () -> Void,
    onDismiss: @escaping @MainActor () -> Void
  ) {
    self.appUpdate = appUpdate
    self.texts = texts
    self.systemSymbol = systemSymbol
    self.onUpdate = onUpdate
    self.onDismiss = onDismiss
  }

  public var body: some View {
    DSAppUpdateLayout {
      information
    } actions: {
      actions
    }
    .dsKeepsClearOfFold()
    .background(.dsBackground)
    .accessibilityAddTraits(.isModal)
  }

  private var information: some View {
    ContentUnavailableView {
      Label {
        Text(texts.title)
      } icon: {
        Image(systemSymbol: systemSymbol)
          .foregroundStyle(.dsAccent)
      }
    } description: {
      Text(texts.message)
    }
  }

  private var actions: some View {
    VStack(spacing: .spacingXS) {
      Button {
        openURL(appUpdate.url)
        onUpdate()
      } label: {
        Text(texts.updateButtonTitle)
      }
      .buttonStyle(.dsPrimary)
      if !appUpdate.isRequired {
        Button(action: onDismiss) {
          Text(texts.dismissButtonTitle)
        }
        .buttonStyle(.dsTertiary)
      }
    }
    .buttonSizing(.flexible)
    .controlSize(.large)
  }
}

/// The buttons stay at the bottom while the text leaves them room. When it does not, as on the watch or with a very large
/// text size, they come after the text and scroll with it.
struct DSAppUpdateLayout<Information: View, Actions: View>: View {
  @ViewBuilder let information: Information
  @ViewBuilder let actions: Actions

  var body: some View {
    ViewThatFits(in: .vertical) {
      information
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom) {
          paddedActions
        }
      ScrollView {
        VStack(spacing: .spacingXS) {
          information
          paddedActions
        }
        .frame(maxWidth: .infinity)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private var paddedActions: some View {
    actions
      #if os(watchOS)
      .scenePadding(.horizontal)
      #else
      .padding(.horizontal, .spacingL)
      .padding(.bottom, .spacingS)
      #endif
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let update = Self("arrow.down.app")
}

#Preview("Forced") {
  DSThemePreview {
    if let url = URL(string: "https://apps.apple.com") {
      DSAppUpdateView(
        appUpdate: DSAppUpdate(isRequired: true, url: url),
        texts: .preview,
        systemSymbol: .update,
        onUpdate: {},
        onDismiss: {}
      )
    }
  }
}

#Preview("Optional over content") {
  DSThemePreview {
    if let url = URL(string: "https://apps.apple.com") {
      DSAppUpdateView(
        appUpdate: DSAppUpdate(isRequired: false, url: url),
        texts: .preview,
        systemSymbol: .update,
        onUpdate: {},
        onDismiss: {}
      )
    }
  }
}

private extension DSAppUpdateTexts {
  static let preview = DSAppUpdateTexts(
    title: "Update available",
    message: "Update the app to get the latest improvements.",
    updateButtonTitle: "Update",
    dismissButtonTitle: "Not now"
  )
}
#endif
