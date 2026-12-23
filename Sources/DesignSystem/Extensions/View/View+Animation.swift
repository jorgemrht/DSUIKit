import SwiftUI

public extension View {
  func dsAnimation(_ animation: Animation?, reduced: Animation? = nil, value: some Equatable) -> some View {
    modifier(DSAnimationModifier(animation: animation, reduced: reduced, value: value))
  }
}

struct DSAnimationModifier<Value: Equatable>: ViewModifier {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  let animation: Animation?
  let reduced: Animation?
  let value: Value

  func body(content: Content) -> some View {
    content.animation(Self.animation(animation, reduced: reduced, reduceMotion: reduceMotion), value: value)
  }

  static func animation(_ animation: Animation?, reduced: Animation?, reduceMotion: Bool) -> Animation? {
    reduceMotion ? reduced : animation
  }
}
