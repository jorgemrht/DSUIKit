@testable import DSUIKit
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
}
