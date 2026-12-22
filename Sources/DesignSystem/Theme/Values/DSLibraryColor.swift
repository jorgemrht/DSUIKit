import SwiftUI

enum DSLibraryColor {
  #if os(macOS)
  static let accent = Color(DSMacAccentStyle())
  #else
  static let accent = Color.accentColor
  #endif
  static let groupedBackground = Color(ColorResource.dsGroupedBackground)
  #if os(watchOS)
  static let groupedBackgroundSecondary = Color(DSWatchContrastStyle.groupedBackgroundSecondary)
  static let separatorOpaque = Color(DSWatchContrastStyle.separatorOpaque)
  static let prominentLabel = Color(DSWatchContrastStyle.prominentLabel)
  #else
  static let groupedBackgroundSecondary = Color(ColorResource.dsGroupedBackgroundSecondary)
  static let separatorOpaque = Color(ColorResource.dsSeparatorOpaque)
  static let prominentLabel = Color(ColorResource.dsProminentLabel)
  #endif
  static let inverseBackground = Color(ColorResource.dsInverseBackground)
  static let inverseLabel = Color(ColorResource.dsInverseLabel)
  static let inverseAccent = Color(ColorResource.dsInverseAccent)
  static let dimming = Color(ColorResource.dsDimming)
  static let shadow = Color(.sRGBLinear, white: 0, opacity: 0.33)
}
