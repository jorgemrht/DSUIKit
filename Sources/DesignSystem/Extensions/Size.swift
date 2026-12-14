import Foundation

public extension CGFloat {
  static let controlSizeS: CGFloat = platformControlSize
  static let controlSizeM: CGFloat = platformControlSize + 4
  static let controlSizeL: CGFloat = platformControlSize + 12
  static let controlSizeXL: CGFloat = platformControlSize + 24

  static let iconSizeM: CGFloat = 24
  static let iconSizeL: CGFloat = 36
}

extension CGFloat {
  static let fieldHeight: CGFloat = .controlSizeS + .spacingXXS

  static var platformControlSize: CGFloat {
    #if os(macOS)
    28
    #elseif os(tvOS)
    66
    #elseif os(visionOS)
    60
    #else
    44
    #endif
  }
}
