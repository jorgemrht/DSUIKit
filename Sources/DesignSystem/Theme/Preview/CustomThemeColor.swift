#if DEBUG || SHOWCASE
#if SHOWCASE
import DSUIKit
#endif
import SwiftUI

struct CustomThemeColor: ShapeStyle, Hashable {
  let light: Color.Resolved
  let dark: Color.Resolved
  let increasedLight: Color.Resolved
  let increasedDark: Color.Resolved

  func resolve(in environment: EnvironmentValues) -> Color.Resolved {
    switch (environment.colorScheme, environment.colorSchemeContrast) {
    case (.dark, .increased): increasedDark
    case (.dark, _): dark
    case (_, .increased): increasedLight
    default: light
    }
  }
}
#endif
