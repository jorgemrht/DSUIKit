import SwiftUI

extension DSAppearanceColor {
  func overWindow(in colors: DSColorTheme) -> Self {
    #if os(visionOS)
    switch value {
    case .role(.groupedBackground) where !colors.setsGroupedBackground: .clear
    case .role(.groupedBackgroundSecondary) where !colors.setsGroupedBackgroundSecondary: Self(Material.regular)
    case .role(.groupedBackgroundTertiary) where !colors.setsGroupedBackgroundTertiary: Self(Material.thick)
    default: self
    }
    #else
    self
    #endif
  }

  func inGroupBox(in colors: DSColorTheme) -> Self {
    switch value {
    case .role(.backgroundSecondary):
      if case .system = colors.backgroundSecondaryStyle { Self(.background, opacity: opacity) } else { self }
    case .role(.backgroundTertiary):
      if case .system = colors.backgroundTertiaryStyle { Self(.background.secondary, opacity: opacity) } else { self }
    default: self
    }
  }
}

extension DSColorTheme {
  var setsLabel: Bool {
    if case .system = labelStyle { false } else { true }
  }

  var setsBackground: Bool {
    if case .system = backgroundStyle { false } else { true }
  }

  var setsGroupedBackground: Bool {
    groupedBackground != DSLibraryColor.groupedBackground
  }

  var setsGroupedBackgroundSecondary: Bool {
    groupedBackgroundSecondary != DSLibraryColor.groupedBackgroundSecondary
  }

  var setsGroupedBackgroundTertiary: Bool {
    groupedBackgroundTertiary != DSLibraryColor.groupedBackgroundTertiary
  }
}
