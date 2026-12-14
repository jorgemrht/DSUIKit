import SwiftUI

struct DSButtonSurface<SurfaceShape: Shape>: ViewModifier {
  let visualState: DSButtonVisualState
  let shape: SurfaceShape
  var shadow: DSShadow?
  var underlay: DSAppearanceColor?

  func body(content: Content) -> some View {
    content
      .background {
        shape.fill(visualState.background)
      }
      .background {
        if let underlay {
          shape.fill(underlay)
        }
      }
      .overlay {
        shape.fill(visualState.overlay)
        shape.stroke(visualState.border, lineWidth: visualState.borderWidth)
      }
      .clipShape(shape)
      .contentShape(shape)
      .dsFocusEffect(shape)
      .dsShadow(shadow)
  }
}

struct DSHitTarget: ViewModifier {
  let minimum: CGFloat

  func body(content: Content) -> some View {
    content
      .contentShape(DSHitTargetShape(minimum: minimum))
  }
}

struct DSHitTargetShape: Shape {
  let minimum: CGFloat

  func path(in rect: CGRect) -> Path {
    let horizontalGrowth = max(0, (minimum - rect.width) / 2)
    let verticalGrowth = max(0, (minimum - rect.height) / 2)
    return Path(rect.insetBy(dx: -horizontalGrowth, dy: -verticalGrowth))
  }
}

#if !os(visionOS)
struct DSGlassButtonSurface: ViewModifier {
  let tint: Color?
  let isInteractive: Bool

  init(appearance: DSButtonAppearance, isEnabled: Bool) {
    tint = (isEnabled ? appearance.background : appearance.disabledBackground)?.color
    isInteractive = isEnabled
  }

  func body(content: Content) -> some View {
    content
      .contentShape(Circle())
      .glassEffect(Glass.regular.tint(tint).interactive(isInteractive), in: Circle())
  }
}
#endif
