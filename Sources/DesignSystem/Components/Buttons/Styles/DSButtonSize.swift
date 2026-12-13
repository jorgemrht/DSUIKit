import SwiftUI

public enum DSButtonSize: Sendable, CaseIterable {
  case small
  case medium
  case large

  init(_ controlSize: ControlSize) {
    self = switch controlSize {
    case .mini, .small: .small
    case .regular: .medium
    case .large, .extraLarge: .large
    @unknown default: .medium
    }
  }

  var minHeight: CGFloat {
    #if os(iOS)
    switch self {
    case .small: 28
    case .medium: 34
    case .large: 50
    }
    #else
    platformHeight
    #endif
  }

  var hitTarget: CGFloat {
    max(minHeight, .controlSizeS)
  }

  var horizontalPadding: CGFloat {
    #if os(iOS)
    switch self {
    case .small: 10
    case .medium: .spacingXS
    case .large: 20
    }
    #else
    switch self {
    case .small: .spacingS
    case .medium: .spacingM
    case .large: .spacingL
    }
    #endif
  }

  var labelFont: Font {
    switch self {
    case .small: .subheadline
    case .medium, .large: .body
    }
  }

  var iconButtonDiameter: CGFloat {
    minHeight
  }

  var iconButtonFont: Font {
    #if os(iOS)
    labelFont
    #else
    glassIconFont
    #endif
  }

  var glassIconDiameter: CGFloat {
    #if os(iOS)
    switch self {
    case .small: 34
    case .medium: .controlSizeS
    case .large: 50
    }
    #else
    platformHeight
    #endif
  }

  var glassIconFont: Font {
    #if os(iOS)
    switch self {
    case .small: .subheadline
    case .medium: .body
    case .large: .title3
    }
    #else
    switch self {
    case .small: .body
    case .medium: .title3
    case .large: .title2
    }
    #endif
  }

  var fabDiameter: CGFloat {
    switch self {
    case .small: .controlSizeS
    case .medium: .controlSizeL
    case .large: .controlSizeXL
    }
  }

  var fabIconSize: CGFloat {
    switch self {
    case .small, .medium: .iconSizeM
    case .large: .iconSizeL
    }
  }

  private var platformHeight: CGFloat {
    switch self {
    case .small: .controlSizeS
    case .medium: .controlSizeM
    case .large: .controlSizeL
    }
  }
}
