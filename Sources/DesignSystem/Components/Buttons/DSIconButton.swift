import SwiftUI

public struct DSIconButton: View {
  private let title: LocalizedStringResource
  private let systemSymbol: DSSystemSymbol
  private let hierarchy: DSButtonHierarchy
  private let role: ButtonRole?
  private let action: @MainActor () -> Void

  public init(
    _ title: LocalizedStringResource,
    systemSymbol: DSSystemSymbol,
    hierarchy: DSButtonHierarchy = .tertiary,
    role: ButtonRole? = nil,
    action: @escaping @MainActor () -> Void
  ) {
    self.title = title
    self.systemSymbol = systemSymbol
    self.hierarchy = hierarchy
    self.role = role
    self.action = action
  }

  public var body: some View {
    Button(title, systemSymbol: systemSymbol, role: role, action: action)
      .buttonStyle(.dsIcon(hierarchy: hierarchy))
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let search = Self("magnifyingglass")
  static let trash = Self("trash")
}

#Preview("Icon buttons") {
  DSThemePreview {
    HStack(spacing: .spacingS) {
      ForEach(DSButtonHierarchy.allCases, id: \.self) { hierarchy in
        DSIconButton("Search", systemSymbol: .search, hierarchy: hierarchy) {}
      }
      DSIconButton("Search", systemSymbol: .search) {}
        .disabled(true)
      DSIconButton("Delete", systemSymbol: .trash, role: .destructive) {}
    }
  }
}
#endif
