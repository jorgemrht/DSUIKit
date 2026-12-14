import SwiftUI

public struct DSIconButton: View {
  private let title: LocalizedStringResource
  private let systemSymbol: DSSystemSymbol
  private let prominence: DSIconButtonProminence
  private let role: ButtonRole?
  private let action: @MainActor () -> Void

  public init(
    _ title: LocalizedStringResource,
    systemSymbol: DSSystemSymbol,
    prominence: DSIconButtonProminence = .plain,
    role: ButtonRole? = nil,
    action: @escaping @MainActor () -> Void
  ) {
    self.title = title
    self.systemSymbol = systemSymbol
    self.prominence = prominence
    self.role = role
    self.action = action
  }

  public var body: some View {
    Button(title, systemSymbol: systemSymbol, role: role, action: action)
      .buttonStyle(.dsIcon(prominence: prominence))
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let search = Self("magnifyingglass")
}

#Preview("Icon buttons") {
  DSThemePreview {
    HStack(spacing: .spacingS) {
      ForEach(DSIconButtonProminence.allCases, id: \.self) { prominence in
        DSIconButton("Search", systemSymbol: .search, prominence: prominence) {}
      }
      DSIconButton("Search", systemSymbol: .search) {}
        .disabled(true)
    }
  }
}
#endif
