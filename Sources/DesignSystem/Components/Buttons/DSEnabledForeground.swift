import SwiftUI

struct DSEnabledForeground: ViewModifier {
  @Environment(\.isEnabled) private var isEnabled

  let color: Color?

  func body(content: Content) -> some View {
    content
      .dsRestoresEnvironment(color == nil || !isEnabled)
      .foregroundStyle(color ?? .clear)
      .dsSavesEnvironment()
  }
}
