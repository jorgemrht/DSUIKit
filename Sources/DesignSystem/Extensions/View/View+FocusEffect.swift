import SwiftUI

extension View {
  @ViewBuilder
  func dsFocusEffect(_ shape: some Shape) -> some View {
    #if os(macOS) || os(watchOS)
    contentShape(.focusEffect, shape)
    #else
    contentShape(.hoverEffect, shape)
      .hoverEffect()
    #endif
  }
}
