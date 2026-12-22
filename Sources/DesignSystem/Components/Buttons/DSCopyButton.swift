import SwiftUI

public struct DSCopyButton: View {
  private let title: LocalizedStringResource
  private let copiedTitle: LocalizedStringResource
  private let systemSymbol: DSSystemSymbol
  private let copiedSystemSymbol: DSSystemSymbol
  private let action: () -> Void

  @State private var copyCount = 0
  @State private var shownCount = 0
  @Environment(\.locale) private var locale

  public init(
    _ title: LocalizedStringResource,
    copiedTitle: LocalizedStringResource,
    systemSymbol: DSSystemSymbol = DSSystemSymbol("doc.on.doc"),
    copiedSystemSymbol: DSSystemSymbol = DSSystemSymbol("checkmark"),
    action: @escaping () -> Void
  ) {
    self.title = title
    self.copiedTitle = copiedTitle
    self.systemSymbol = systemSymbol
    self.copiedSystemSymbol = copiedSystemSymbol
    self.action = action
  }

  public var body: some View {
    let isCopied = copyCount != shownCount

    Button {
      action()
      copyCount += 1
      copiedTitle.announce(in: locale)
    } label: {
      Label {
        Text(isCopied ? copiedTitle : title)
      } icon: {
        Image(systemSymbol: isCopied ? copiedSystemSymbol : systemSymbol)
          .contentTransition(.symbolEffect(.replace))
      }
    }
    .dsAnimation(.default, value: isCopied)
    .task(id: copyCount) {
      guard copyCount != shownCount else { return }
      do {
        try await Task.sleep(for: .seconds(1.4))
      } catch {
        return
      }
      shownCount = copyCount
    }
  }
}

#if DEBUG
#Preview("Copy button") {
  DSThemePreview {
    VStack(spacing: .spacingS) {
      DSCopyButton("Copy link", copiedTitle: "Copied") {}
        .buttonStyle(.dsSecondary)
      DSCopyButton("Copy link", copiedTitle: "Copied") {}
        .labelStyle(.iconOnly)
        .buttonStyle(.dsTertiary)
    }
  }
}
#endif
