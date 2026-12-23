import DSUIKit
import Foundation

struct LengthTokenSample: Identifiable {
  let name: String
  let value: CGFloat

  var id: String {
    name
  }

  var points: Int {
    Int(value.rounded())
  }

  static let spacing = [
    Self(name: ".spacingXXXXS", value: .spacingXXXXS),
    Self(name: ".spacingXXXS", value: .spacingXXXS),
    Self(name: ".spacingXXS", value: .spacingXXS),
    Self(name: ".spacingXS", value: .spacingXS),
    Self(name: ".spacingS", value: .spacingS),
    Self(name: ".spacingM", value: .spacingM),
    Self(name: ".spacingL", value: .spacingL),
    Self(name: ".spacingXL", value: .spacingXL),
    Self(name: ".spacingXXL", value: .spacingXXL)
  ]

  static let cornerRadius = [
    Self(name: ".cornerRadiusNone", value: .cornerRadiusNone),
    Self(name: ".cornerRadiusXS", value: .cornerRadiusXS),
    Self(name: ".cornerRadiusS", value: .cornerRadiusS),
    Self(name: ".cornerRadiusM", value: .cornerRadiusM),
    Self(name: ".cornerRadiusL", value: .cornerRadiusL),
    Self(name: ".cornerRadiusXL", value: .cornerRadiusXL),
    Self(name: ".cornerRadiusXXL", value: .cornerRadiusXXL)
  ]

  static let controlSize = [
    Self(name: ".controlSizeS", value: .controlSizeS),
    Self(name: ".controlSizeM", value: .controlSizeM),
    Self(name: ".controlSizeL", value: .controlSizeL),
    Self(name: ".controlSizeXL", value: .controlSizeXL)
  ]

  static let iconSize = [
    Self(name: ".iconSizeS", value: .iconSizeS),
    Self(name: ".iconSizeM", value: .iconSizeM),
    Self(name: ".iconSizeL", value: .iconSizeL)
  ]
}
