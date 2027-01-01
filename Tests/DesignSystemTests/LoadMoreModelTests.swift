@testable import DSUIKit
import SwiftUI
import Testing

struct LoadMoreCase {
  let isLoading: Bool
  let hasFailed: Bool
  let isVisible: Bool
  let expected: Bool
}

struct RowCase {
  let isLoading: Bool
  let hasFailed: Bool
  let expected: DSLoadMoreRow.Content
}

@MainActor
struct LoadMoreModelTests {
  @Test(arguments: [
    LoadMoreCase(isLoading: false, hasFailed: false, isVisible: true, expected: true),
    LoadMoreCase(isLoading: true, hasFailed: false, isVisible: true, expected: false),
    LoadMoreCase(isLoading: false, hasFailed: false, isVisible: false, expected: false),
    LoadMoreCase(isLoading: true, hasFailed: false, isVisible: false, expected: false),
    LoadMoreCase(isLoading: false, hasFailed: true, isVisible: true, expected: false),
    LoadMoreCase(isLoading: true, hasFailed: true, isVisible: true, expected: false),
    LoadMoreCase(isLoading: false, hasFailed: true, isVisible: false, expected: false),
    LoadMoreCase(isLoading: true, hasFailed: true, isVisible: false, expected: false)
  ])
  func `the row loads only while idle, visible and not failed`(scenario: LoadMoreCase) {
    let shouldLoad = DSLoadMoreRow.shouldLoad(
      isLoading: scenario.isLoading,
      hasFailed: scenario.hasFailed,
      isVisible: scenario.isVisible
    )

    #expect(shouldLoad == scenario.expected)
  }

  @Test(arguments: [
    RowCase(isLoading: false, hasFailed: true, expected: .retry),
    RowCase(isLoading: false, hasFailed: false, expected: .nothing),
    RowCase(isLoading: true, hasFailed: true, expected: .progress),
    RowCase(isLoading: true, hasFailed: false, expected: .progress)
  ])
  func `the row is empty only while it is neither loading nor failed`(scenario: RowCase) {
    let content = DSLoadMoreRow.content(isLoading: scenario.isLoading, hasFailed: scenario.hasFailed)

    #expect(content == scenario.expected)
  }

  #if !os(watchOS)
  @Test func `the row asks for every page that arrives at once while it is on screen`() async throws {
    let list = InstantList()
    let window = HostWindow(InstantListView(list: list))
    for _ in 0 ..< 10 {
      try await window.settle()
    }

    #expect(list.pages == 5)
  }
  #endif

  #if os(macOS)
  @Test func `VoiceOver finds the title of the loading row`() async throws {
    let window = HostWindow(DSLoadMoreRow(
      isLoading: true,
      hasFailed: false,
      loadingTitle: "Loading more…",
      retryButtonTitle: "Try again"
    ) {}
      .environment(\.accessibilityEnabled, true))
    try await window.settle()
    let indicator = try #require(
      window.accessibleElement(.busyIndicator) ?? window.accessibleElement(.progressIndicator)
    )

    #expect(indicator.value(forKey: "accessibilityLabel") as? String == "Loading more…")
  }

  @Test func `the retry button asks for the page again`() async throws {
    var requests = 0
    let window = HostWindow(DSLoadMoreRow(
      isLoading: false,
      hasFailed: true,
      loadingTitle: "Loading more…",
      retryButtonTitle: "Try again"
    ) { requests += 1 }
      .environment(\.accessibilityEnabled, true))
    try await window.settle()
    let button = try #require(window.accessibleElement(.button))
    #expect(button.value(forKey: "accessibilityLabel") as? String == "Try again")
    #expect(requests == 0)

    _ = button.perform(#selector(NSAccessibilityButton.accessibilityPerformPress))

    #expect(requests == 1)
  }
  #endif
}

#if !os(watchOS)
@MainActor
@Observable
private final class InstantList {
  var pages = 0
  var isLoading = false

  func loadMore() {
    guard pages < 5 else { return }
    isLoading = true
    pages += 1
    isLoading = false
  }
}

private struct InstantListView: View {
  let list: InstantList

  var body: some View {
    VStack {
      Text(verbatim: "\(list.pages)")
      DSLoadMoreRow(
        isLoading: list.isLoading,
        hasFailed: false,
        loadingTitle: "Loading more…",
        retryButtonTitle: "Try again"
      ) { list.loadMore() }
    }
  }
}
#endif
