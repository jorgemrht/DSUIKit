import SwiftUI

public struct DSWelcomeView: View {
  private let icon: Image
  private let title: LocalizedStringResource
  private let features: [DSFeatureRow]
  private let buttonTitle: LocalizedStringResource
  private let action: @MainActor () -> Void

  public init(
    icon: Image,
    title: LocalizedStringResource,
    features: [DSFeatureRow],
    buttonTitle: LocalizedStringResource,
    action: @escaping @MainActor () -> Void
  ) {
    self.icon = icon
    self.title = title
    self.features = features
    self.buttonTitle = buttonTitle
    self.action = action
  }

  public var body: some View {
    DSMessageView(title: title) {
      icon
        .resizable()
        .scaledToFit()
        .frame(width: Self.iconSize, height: Self.iconSize)
        .foregroundStyle(.dsAccent)
        .accessibilityIgnoresInvertColors()
        .accessibilityHidden(true)
    } content: {
      ForEach(features.enumerated(), id: \.offset) { _, feature in
        feature
      }
    } actions: {
      Button(action: action) {
        Text(buttonTitle)
      }
      .buttonStyle(.dsPrimary)
      #if !os(tvOS) && !os(watchOS)
      .keyboardShortcut(.defaultAction)
      #endif
    }
  }

  static var iconSize: CGFloat {
    #if os(watchOS)
    56
    #elseif os(tvOS)
    160
    #else
    96
    #endif
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let gift = Self("app.gift.fill")
  static let devices = Self("ipad.and.iphone")
  static let link = Self("link")
  static let terminal = Self("terminal")
}

#Preview("Welcome") {
  DSThemePreview {
    DSWelcomeView(
      icon: Image(systemSymbol: .gift),
      title: "Welcome to the app",
      features: [
        DSFeatureRow(title: "Look and touch", subtitle: "Use it from any of your devices.", systemSymbol: .devices),
        DSFeatureRow(title: "Share a link", subtitle: "Choose what each person can do.", systemSymbol: .link),
        DSFeatureRow(title: "For your agents", subtitle: "They use it from the terminal.", systemSymbol: .terminal)
      ],
      buttonTitle: "Continue"
    ) {}
  }
}
#endif
