import SwiftUI

struct DSRequestedBorder: ViewModifier {
  @Environment(\.accessibilityShowBorders) private var showsBorders

  func body(content: Content) -> some View {
    content.overlay {
      if showsBorders {
        Circle().strokeBorder(.dsLabel.secondary)
      }
    }
  }
}
