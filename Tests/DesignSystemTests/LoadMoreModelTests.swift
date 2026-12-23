@testable import DSUIKit
import SwiftUI
import Testing

struct LoadMoreCase {
  let isLoading: Bool
  let hasFailed: Bool
  let isVisible: Bool
  let expected: Bool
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
      DSLoadMoreRow(isLoading: list.isLoading, hasFailed: false) { list.loadMore() }
    }
  }
}
#endif
