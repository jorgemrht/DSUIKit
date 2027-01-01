import DSUIKit
import Foundation

struct OpacityTokenSample: Identifiable {
  let name: String
  let value: Double

  var id: String {
    name
  }

  static let all = [
    Self(name: ".opacityDisabledControl", value: .opacityDisabledControl),
    Self(name: ".opacityPressedContent", value: .opacityPressedContent)
  ]
}
