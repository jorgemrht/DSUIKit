import SwiftUI

enum DSLibraryColor {
  #if os(macOS)
  static let accent = Color(DSMacAccentStyle())
  #else
  static let accent = Color.accentColor
  #endif
  #if os(iOS)
  static let groupedBackground = Color(uiColor: .systemGroupedBackground)
  static let groupedBackgroundSecondary = Color(uiColor: .secondarySystemGroupedBackground)
  static let groupedBackgroundTertiary = Color(uiColor: .tertiarySystemGroupedBackground)
  #elseif os(watchOS)
  static let groupedBackground = Color(ColorResource.dsGroupedBackground)
  static let groupedBackgroundSecondary = Color(DSWatchContrastStyle.groupedBackgroundSecondary)
  static let groupedBackgroundTertiary = Color(DSWatchContrastStyle.groupedBackgroundTertiary)
  #else
  static let groupedBackground = Color(ColorResource.dsGroupedBackground)
  static let groupedBackgroundSecondary = Color(ColorResource.dsGroupedBackgroundSecondary)
  static let groupedBackgroundTertiary = Color(ColorResource.dsGroupedBackgroundTertiary)
  #endif
  #if os(watchOS)
  static let separatorOpaque = Color(DSWatchContrastStyle.separatorOpaque)
  static let prominentLabel = Color(DSWatchContrastStyle.prominentLabel)
  #else
  static let separatorOpaque = Color(ColorResource.dsSeparatorOpaque)
  static let prominentLabel = Color(ColorResource.dsProminentLabel)
  #endif
  static let dimming = Color(ColorResource.dsDimming)
  static let shadow = Color(.sRGBLinear, white: 0, opacity: 0.33)
}
