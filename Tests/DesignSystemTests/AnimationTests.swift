@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct AnimationTests {
  nonisolated private static let animations: [Animation] = [.snappy, .smooth, .default, .spring]

  @Test(arguments: animations)
  func `the animation plays while reduce motion is off`(animation: Animation) {
    #expect(DSAnimationModifier<Bool>.animation(animation, reduced: .easeInOut, reduceMotion: false) == animation)
  }

  @Test(arguments: animations)
  func `reduce motion removes the animation`(animation: Animation) {
    #expect(DSAnimationModifier<Bool>.animation(animation, reduced: nil, reduceMotion: true) == nil)
  }

  @Test(arguments: animations)
  func `reduce motion plays the reduced animation`(animation: Animation) {
    #expect(DSAnimationModifier<Bool>.animation(animation, reduced: .easeInOut, reduceMotion: true) == .easeInOut)
  }

  @Test(arguments: [false, true])
  func `no animation stays no animation`(reduceMotion: Bool) {
    #expect(DSAnimationModifier<Bool>.animation(nil, reduced: nil, reduceMotion: reduceMotion) == nil)
  }
}
