import SwiftUI

public struct DSLoadMoreRow: View {
  private let isLoading: Bool
  private let hasFailed: Bool
  private let loadingTitle: LocalizedStringResource
  private let retryButtonTitle: LocalizedStringResource
  private let loadMore: @MainActor () -> Void
  private let update = UUID()
  @State private var isVisible = false
  @Environment(\.locale) private var locale

  public init(
    isLoading: Bool,
    hasFailed: Bool,
    loadingTitle: LocalizedStringResource,
    retryButtonTitle: LocalizedStringResource,
    loadMore: @escaping @MainActor () -> Void
  ) {
    self.isLoading = isLoading
    self.hasFailed = hasFailed
    self.loadingTitle = loadingTitle
    self.retryButtonTitle = retryButtonTitle
    self.loadMore = loadMore
  }

  public var body: some View {
    ZStack {
      switch Self.content(isLoading: isLoading, hasFailed: hasFailed) {
      case .progress:
        ProgressView()
          .progressViewStyle(.circular)
          #if os(tvOS)
          .modifier(FocusedRowTint())
          #endif
          .accessibilityLabel(Text(loadingTitle))
      case .retry:
        retryButton
      case .nothing:
        EmptyView()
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

private extension DSLoadMoreRow {
  var retryButton: some View {
    #if os(tvOS)
    Button(retryButtonTitle, action: retry)
    #else
    Button(action: retry) {
      Text(retryButtonTitle)
        .frame(maxWidth: .infinity, minHeight: .controlSizeS)
        .contentShape(.rect)
    }
    .buttonStyle(.dsTertiary)
    #endif
  }

  func retry() {
    loadMore()
    loadingTitle.announce(in: locale)
  }
}

extension DSLoadMoreRow {
  enum Content: Equatable {
    case progress
    case retry
    case nothing
  }

  static func content(isLoading: Bool, hasFailed: Bool) -> Content {
    if isLoading { return .progress }
    return hasFailed ? .retry : .nothing
  }

  static func shouldLoad(isLoading: Bool, hasFailed: Bool, isVisible: Bool) -> Bool {
    isVisible && !isLoading && !hasFailed
  }

  private func requestLoadIfNeeded() {
    guard Self.shouldLoad(isLoading: isLoading, hasFailed: hasFailed, isVisible: isVisible) else { return }
    loadMore()
  }
}

#if os(tvOS)
private struct FocusedRowTint: ViewModifier {
  @Environment(\.isFocused) private var isFocused

  func body(content: Content) -> some View {
    content
      .dsRestoresEnvironment(!isFocused)
      .tint(isFocused ? AnyShapeStyle(.black) : nil)
      .dsSavesEnvironment()
  }
}
#endif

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
      DSLoadMoreRow(
        isLoading: true,
        hasFailed: false,
        loadingTitle: "Loading more rows",
        retryButtonTitle: "Try again"
      ) {}
    }
  }
}

#Preview("Load more after a failure") {
  DSThemePreview {
    List {
      ForEach(0 ..< 5, id: \.self) { index in
        Text(verbatim: "Row \(index)")
      }
      DSLoadMoreRow(
        isLoading: false,
        hasFailed: true,
        loadingTitle: "Loading more rows",
        retryButtonTitle: "Try again"
      ) {}
    }
  }
}
#endif
