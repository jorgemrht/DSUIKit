import SwiftUI

public struct DSLoadMoreRow: View {
  private let isLoading: Bool
  private let hasFailed: Bool
  private let loadMore: @MainActor () -> Void
  private let update = UUID()
  @State private var isVisible = false

  public init(isLoading: Bool, hasFailed: Bool, loadMore: @escaping @MainActor () -> Void) {
    self.isLoading = isLoading
    self.hasFailed = hasFailed
    self.loadMore = loadMore
  }

  public var body: some View {
    ZStack {
      if isLoading {
        ProgressView()
          .progressViewStyle(.circular)
      }
    }
    .frame(maxWidth: .infinity, minHeight: .controlSizeS)
    .hidingListRowSeparator()
    .listRowBackground(Color.clear)
    .onAppear {
      isVisible = true
      requestLoadIfNeeded()
    }
    .onDisappear {
      isVisible = false
    }
    .onChange(of: update) {
      requestLoadIfNeeded()
    }
  }
}

extension DSLoadMoreRow {
  static func shouldLoad(isLoading: Bool, hasFailed: Bool, isVisible: Bool) -> Bool {
    isVisible && !isLoading && !hasFailed
  }

  private func requestLoadIfNeeded() {
    guard Self.shouldLoad(isLoading: isLoading, hasFailed: hasFailed, isVisible: isVisible) else { return }
    loadMore()
  }
}

private extension View {
  func hidingListRowSeparator() -> some View {
    #if os(tvOS) || os(watchOS)
    self
    #else
    listRowSeparator(.hidden)
    #endif
  }
}

#if DEBUG
#Preview("Load more") {
  DSThemePreview {
    List {
      ForEach(0 ..< 5, id: \.self) { index in
        Text(verbatim: "Row \(index)")
      }
      DSLoadMoreRow(isLoading: true, hasFailed: false) {}
    }
  }
}
#endif
