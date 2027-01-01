import SwiftUI

public extension View {
  func dsBusy(_ isBusy: Bool, title: LocalizedStringResource? = nil) -> some View {
    modifier(DSBusyModifier(isBusy: isBusy, title: title))
  }
}

struct DSBusy: Equatable {
  let isBusy: Bool
  let title: LocalizedStringResource?
  var isEnabled = true
  var hasLasted = true

  var isShown: Bool {
    isBusy && hasLasted
  }
}

extension EnvironmentValues {
  @Entry var dsBusy: DSBusy?
}

struct DSBusyModifier: ViewModifier {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.locale) private var locale
  @State private var hasLasted: Bool

  private let isBusy: Bool
  private let title: LocalizedStringResource?
  private let delay: Duration

  init(isBusy: Bool, title: LocalizedStringResource?, delay: Duration = .milliseconds(150)) {
    self.isBusy = isBusy
    self.title = title
    self.delay = delay
    _hasLasted = State(initialValue: isBusy)
  }

  func body(content: Content) -> some View {
    content
      .disabled(isBusy)
      .environment(\.dsBusy, DSBusy(isBusy: isBusy, title: title, isEnabled: isEnabled, hasLasted: hasLasted))
      .task(id: isBusy) {
        guard isBusy else {
          hasLasted = false
          return
        }
        guard !hasLasted, await isStillBusy() else { return }
        hasLasted = true
        title?.announce(in: locale)
      }
  }
}

private extension DSBusyModifier {
  func isStillBusy() async -> Bool {
    do {
      try await Task.sleep(for: delay)
      return true
    } catch {
      return false
    }
  }
}

struct DSBusyLabel: ViewModifier {
  @Environment(\.isEnabled) private var isEnabled

  let busy: DSBusy?

  func body(content: Content) -> some View {
    if let busy {
      ZStack {
        content
          .opacity(busy.isShown ? 0 : 1)
          .overlay {
            if busy.isShown, busy.title == nil {
              indicator
            }
          }
        if busy.isShown, let title = busy.title {
          Label { Text(title) } icon: { indicator }
        }
      }
      .environment(\.isEnabled, isEnabled)
      .accessibilityElement(children: .ignore)
      .accessibilityLabel { _ in content.labelStyle(.titleOnly) }
      .accessibilityValue(busy.title ?? "", isEnabled: busy.isShown && busy.title != nil)
      .disabled(busy.isBusy)
    } else {
      content
    }
  }

  private var indicator: some View {
    Image(systemSymbol: .activity)
      .symbolEffect(.variableColor.iterative.dimInactiveLayers.nonReversing, options: .repeating)
  }
}

private extension DSSystemSymbol {
  static let activity = Self("progress.indicator")
}

#if DEBUG
#Preview("Busy buttons") {
  DSThemePreview {
    VStack(spacing: .spacingS) {
      Button {} label: { Text(verbatim: "Sign in") }
        .buttonStyle(.dsPrimary)
        .dsBusy(true, title: "Signing in…")
      Button {} label: { Text(verbatim: "Save") }
        .buttonStyle(.dsSecondary)
        .dsBusy(true)
      DSIconButton("Refresh", systemSymbol: DSSystemSymbol("arrow.clockwise")) {}
        .dsBusy(true)
    }
  }
}
#endif
