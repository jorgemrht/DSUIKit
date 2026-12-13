@testable import dsUIkit
import SwiftUI
import Testing

struct SkeletonStateCase: CustomTestStringConvertible {
  let appearance: DSSkeletonAppearance
  let isLoading: Bool
  let reduceMotion: Bool
  let expected: DSSkeletonVisualState

  var testDescription: String {
    "\(appearance.tint == nil ? "standard" : "tinted") loading=\(isLoading) reduceMotion=\(reduceMotion)"
  }
}

struct SkeletonModelTests {
  @Test(arguments: [
    SkeletonStateCase(
      appearance: .standard,
      isLoading: false,
      reduceMotion: false,
      expected: DSSkeletonVisualState(
        redactionReasons: [],
        grayscale: 0,
        tint: .white,
        isDisabled: false,
        isAccessibilityHidden: false,
        showsShimmer: false
      )
    ),
    SkeletonStateCase(
      appearance: .tinted(.red),
      isLoading: false,
      reduceMotion: true,
      expected: DSSkeletonVisualState(
        redactionReasons: [],
        grayscale: 0,
        tint: .white,
        isDisabled: false,
        isAccessibilityHidden: false,
        showsShimmer: false
      )
    ),
    SkeletonStateCase(
      appearance: .standard,
      isLoading: true,
      reduceMotion: false,
      expected: DSSkeletonVisualState(
        redactionReasons: .placeholder,
        grayscale: 1,
        tint: .white,
        isDisabled: true,
        isAccessibilityHidden: true,
        showsShimmer: true
      )
    ),
    SkeletonStateCase(
      appearance: .tinted(.red),
      isLoading: true,
      reduceMotion: false,
      expected: DSSkeletonVisualState(
        redactionReasons: .placeholder,
        grayscale: 1,
        tint: .red,
        isDisabled: true,
        isAccessibilityHidden: true,
        showsShimmer: true
      )
    ),
    SkeletonStateCase(
      appearance: .standard,
      isLoading: true,
      reduceMotion: true,
      expected: DSSkeletonVisualState(
        redactionReasons: .placeholder,
        grayscale: 1,
        tint: .white,
        isDisabled: true,
        isAccessibilityHidden: true,
        showsShimmer: false
      )
    )
  ])
  func `visual state follows loading and reduce motion`(testCase: SkeletonStateCase) {
    let state = testCase.appearance.visualState(isLoading: testCase.isLoading, reduceMotion: testCase.reduceMotion)
    #expect(state == testCase.expected)
  }
}
