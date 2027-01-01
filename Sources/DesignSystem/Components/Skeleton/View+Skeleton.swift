import SwiftUI

public extension View {
  func dsSkeleton(
    _ isLoading: Bool,
    message: LocalizedStringResource? = nil,
    appearance: DSSkeletonAppearance = .default
  ) -> some View {
    modifier(DSSkeletonModifier(isLoading: isLoading, message: message, appearance: appearance))
  }
}

struct DSSkeletonVisualState: Equatable {
  let redactionReasons: RedactionReasons
  let grayscale: Double
  let tint: Color
  let isDisabled: Bool
  let isAccessibilityHidden: Bool
  let showsShimmer: Bool
}

extension DSSkeletonAppearance {
  func visualState(isLoading: Bool, reduceMotion: Bool) -> DSSkeletonVisualState {
    DSSkeletonVisualState(
      redactionReasons: isLoading ? .placeholder : [],
      grayscale: isLoading ? 1 : 0,
      tint: isLoading ? tint ?? .white : .white,
      isDisabled: isLoading,
      isAccessibilityHidden: isLoading,
      showsShimmer: isLoading && !reduceMotion
    )
  }
}

private struct DSSkeletonModifier: ViewModifier {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  let isLoading: Bool
  let message: LocalizedStringResource?
  let appearance: DSSkeletonAppearance

  func body(content: Content) -> some View {
    let state = appearance.visualState(isLoading: isLoading, reduceMotion: reduceMotion)

    content
      .redacted(reason: state.redactionReasons)
      .grayscale(state.grayscale)
      .disabled(state.isDisabled)
      .colorMultiply(state.tint)
      .accessibilityHidden(state.isAccessibilityHidden)
      .mask {
        DSSkeletonMask(showsShimmer: state.showsShimmer)
          .compositingGroup()
          .padding(isLoading ? -.spacingM : -.unclippedMaskOutset)
          .ignoresSafeArea()
      }
      .overlay {
        if isLoading, let message {
          Color.clear
            .allowsHitTesting(false)
            .accessibilityElement()
            .accessibilityLabel(Text(message))
        }
      }
  }
}

private extension CGFloat {
  static let unclippedMaskOutset: CGFloat = 1000
}

private struct DSSkeletonMask: View {
  let showsShimmer: Bool

  var body: some View {
    if showsShimmer {
      Color.black.keyframeAnimator(initialValue: 0.0) { _, phase in
        DSSkeletonShimmer(phase: phase)
      } keyframes: { _ in
        LinearKeyframe(2, duration: 1.4)
      }
    } else {
      Color.black
    }
  }
}

private struct DSSkeletonShimmer: View {
  let phase: Double

  var body: some View {
    LinearGradient(
      colors: [.black.opacity(.skeletonDim), .black, .black.opacity(.skeletonDim)],
      startPoint: UnitPoint(x: phase - 1, y: 0.5),
      endPoint: UnitPoint(x: phase, y: 0.5)
    )
  }
}

private extension Double {
  #if os(visionOS)
  static let skeletonDim: Double = 0.8
  #else
  static let skeletonDim: Double = 0.4
  #endif
}

#if DEBUG
#Preview("Skeleton") {
  DSThemePreview {
    VStack(spacing: .spacingS) {
      ForEach(0 ..< 3, id: \.self) { _ in
        VStack(alignment: .leading, spacing: .spacingXXS) {
          Text(verbatim: "Placeholder title")
            .font(.headline)
          Text(verbatim: "Placeholder subtitle for the row")
            .foregroundStyle(.dsLabel.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .dsCard(.bordered)
      }
    }
    .padding(.spacingS)
    .dsSkeleton(true)
  }
}
#endif
