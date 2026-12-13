import SwiftUI

struct DSButtonVisualState {
  let foreground: DSAppearanceColor
  let background: DSAppearanceColor
  let border: DSAppearanceColor
  let borderWidth: CGFloat
  let overlay: DSAppearanceColor
}

extension DSButtonAppearance {
  func visualState(isEnabled: Bool, isPressed: Bool, showsBorders: Bool = false) -> DSButtonVisualState {
    let resolvedForeground = if !isEnabled {
      disabledForeground
    } else if isPressed {
      pressedForeground ?? foreground
    } else {
      foreground
    }
    let resolvedBackground = isEnabled ? background : disabledBackground
    let stateBorder = isEnabled ? border : disabledBorder
    let needsVisibleEdge = showsBorders && background == nil && border == nil
    let resolvedBorder = needsVisibleEdge ? Self.visibleEdge : stateBorder
    let resolvedOverlay = isEnabled && isPressed
      ? DSAppearanceColor(pressedOverlay, opacity: pressedOverlayOpacity)
      : .clear

    return DSButtonVisualState(
      foreground: resolvedForeground,
      background: resolvedBackground ?? .clear,
      border: resolvedBorder ?? .clear,
      borderWidth: resolvedBorder == nil ? 0 : 1,
      overlay: resolvedOverlay
    )
  }

  static let visibleEdge = DSAppearanceColor(.dsSeparator.opaque)
}
