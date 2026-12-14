import dsUIkit
import Foundation

struct OpacityTokenSample: Identifiable {
  let name: String
  let value: Double

  var id: String {
    name
  }

  static let all = [
    Self(name: ".opacityDisabled", value: .opacityDisabled),
    Self(name: ".opacityDisabledSubtle", value: .opacityDisabledSubtle),
    Self(name: ".opacityDisabledOutline", value: .opacityDisabledOutline),
    Self(name: ".opacityDisabledFill", value: .opacityDisabledFill),
    Self(name: ".opacityDisabledControl", value: .opacityDisabledControl),
    Self(name: ".opacityPressedContent", value: .opacityPressedContent),
    Self(name: ".opacityPressedOverlay", value: .opacityPressedOverlay),
    Self(name: ".opacityPressedFill", value: .opacityPressedFill)
  ]
}
