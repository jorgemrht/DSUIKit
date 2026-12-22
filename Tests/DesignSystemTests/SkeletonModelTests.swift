@testable import DSUIKit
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
      appearance: .default,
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
      appearance: .default,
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
      appearance: .default,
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
  func `visual state follows loading and reduce motion`(scenario: SkeletonStateCase) {
    let state = scenario.appearance.visualState(isLoading: scenario.isLoading, reduceMotion: scenario.reduceMotion)
    #expect(state == scenario.expected)
  }
}
