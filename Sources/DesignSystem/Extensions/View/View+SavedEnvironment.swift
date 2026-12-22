import SwiftUI

/// Some modifiers write to the environment and have no value that leaves it as it was: `tint(nil)` removes the tint the
/// app set above. An `if` around them gives the content a new identity each time it changes, and with it the content
/// loses its state. Between these two, such a modifier is always there and takes effect only when it should:
///
///     content
///       .dsRestoresEnvironment(accent == nil)
///       .tint(accent)
///       .dsSavesEnvironment()
///
/// The environment has to be saved in the transform. The one that `@Environment(\.self)` reads is not the same: with it,
/// a grouped form loses the corners of its sections on macOS.
extension View {
  func dsSavesEnvironment() -> some View {
    transformEnvironment(\.self) { environment in
      environment.dsSavedEnvironment = environment
    }
  }

  func dsRestoresEnvironment(_ isRestored: Bool) -> some View {
    transformEnvironment(\.self) { environment in
      if isRestored, let saved = environment.dsSavedEnvironment {
        environment = saved
      }
    }
  }
}

private extension EnvironmentValues {
  @Entry var dsSavedEnvironment: EnvironmentValues?
}
