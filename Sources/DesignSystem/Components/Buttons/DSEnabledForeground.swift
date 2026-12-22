import SwiftUI

struct DSEnabledForeground: ViewModifier {
  @Environment(\.isEnabled) private var isEnabled

  let color: Color?

  func body(content: Content) -> some View {
    if let color, isEnabled {
      content.foregroundStyle(color)
    } else {
      content
    }
  }
}
