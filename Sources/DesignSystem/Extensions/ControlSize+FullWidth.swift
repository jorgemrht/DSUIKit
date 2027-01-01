import SwiftUI

extension ControlSize {
  static var fullWidthButton: ControlSize {
    #if os(macOS)
    .extraLarge
    #else
    .large
    #endif
  }
}
