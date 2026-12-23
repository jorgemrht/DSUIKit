import SwiftUI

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
