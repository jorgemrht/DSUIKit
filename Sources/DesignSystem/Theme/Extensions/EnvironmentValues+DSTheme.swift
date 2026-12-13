import SwiftUI

public extension EnvironmentValues {
  @Entry var dsTheme: DSTheme = .default
}

extension EnvironmentValues {
  @Entry var dsResolvingRoles: Set<DSColorRole> = []

  var withoutResolvingRoles: Self {
    var environment = self
    environment.dsResolvingRoles = []
    return environment
  }

  func resolving(_ role: DSColorRole) -> Self {
    var environment = self
    environment.dsResolvingRoles.insert(role)
    return environment
  }
}
