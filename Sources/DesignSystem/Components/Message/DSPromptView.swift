import SwiftUI

public struct DSPromptView<Content: View>: View {
  private let systemSymbol: DSSystemSymbol
  private let title: LocalizedStringResource
  private let subtitle: LocalizedStringResource?
  private let buttonTitle: LocalizedStringResource
  private let action: @MainActor () -> Void
  private let secondaryButtonTitle: LocalizedStringResource?
  private let secondaryAction: (@MainActor () -> Void)?
  private let content: Content

  public init(
    systemSymbol: DSSystemSymbol,
    title: LocalizedStringResource,
    buttonTitle: LocalizedStringResource,
    action: @escaping @MainActor () -> Void,
    secondaryButtonTitle: LocalizedStringResource? = nil,
    secondaryAction: (@MainActor () -> Void)? = nil,
    @ViewBuilder content: () -> Content
  ) {
    self.systemSymbol = systemSymbol
    self.title = title
    subtitle = nil
    self.buttonTitle = buttonTitle
    self.action = action
    self.secondaryButtonTitle = secondaryButtonTitle
    self.secondaryAction = secondaryAction
    self.content = content()
  }

  public var body: some View {
    DSMessageView(title: title, subtitle: subtitle) {
      Image(systemSymbol: systemSymbol)
        .font(.largeTitle)
        .imageScale(.large)
        .foregroundStyle(.dsAccent)
        .accessibilityHidden(true)
    } content: {
      content
    } actions: {
      Button(buttonTitle, action: action)
        .buttonStyle(.dsPrimary)
        #if !os(tvOS) && !os(watchOS)
        .keyboardShortcut(.defaultAction)
        #endif
      if let secondaryButtonTitle, let secondaryAction {
        Button(secondaryButtonTitle, action: secondaryAction)
          .buttonStyle(.dsSecondary)
          #if !os(tvOS) && !os(watchOS)
          .keyboardShortcut(.cancelAction)
          #endif
      }
    }
  }
}

public extension DSPromptView where Content == EmptyView {
  init(
    systemSymbol: DSSystemSymbol,
    title: LocalizedStringResource,
    subtitle: LocalizedStringResource,
    buttonTitle: LocalizedStringResource,
    action: @escaping @MainActor () -> Void,
    secondaryButtonTitle: LocalizedStringResource? = nil,
    secondaryAction: (@MainActor () -> Void)? = nil
  ) {
    self.systemSymbol = systemSymbol
    self.title = title
    self.subtitle = subtitle
    self.buttonTitle = buttonTitle
    self.action = action
    self.secondaryButtonTitle = secondaryButtonTitle
    self.secondaryAction = secondaryAction
    content = EmptyView()
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let bell = Self("bell.badge.fill")
  static let backup = Self("arrow.counterclockwise.icloud")
  static let certificate = Self("lock.shield")
  static let question = Self("checkmark.seal")
  static let lock = Self("lock")
}

#Preview("One button") {
  DSThemePreview {
    DSPromptView(
      systemSymbol: .bell,
      title: "Notifications",
      subtitle: "The app tells you when someone writes to you. You can change this later in Settings.",
      buttonTitle: "Continue",
      action: {}
    )
  }
}

#Preview("Two buttons") {
  DSThemePreview {
    DSPromptView(
      systemSymbol: .backup,
      title: "Save a copy",
      subtitle: "Do you want to keep a copy of your data on all your devices?",
      buttonTitle: "Save a copy",
      action: {},
      secondaryButtonTitle: "Not now",
      secondaryAction: {}
    )
  }
}

#Preview("Your own view") {
  DSThemePreview {
    DSPromptView(
      systemSymbol: .certificate,
      title: "Install the certificate",
      buttonTitle: "Install",
      action: {},
      secondaryButtonTitle: "Cancel",
      secondaryAction: {}
    ) {
      DSFeatureRow(title: "What it is", subtitle: "It tells your devices who they talk to.", systemSymbol: .question)
      DSFeatureRow(title: "Why it is needed", subtitle: "Your links travel encrypted.", systemSymbol: .lock)
    }
  }
}
#endif
