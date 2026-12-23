#if os(watchOS)
import SwiftUI

struct DSWatchContrastStyle: ShapeStyle, Hashable {
  let standard: ColorResource
  let increased: Color.Resolved

  func resolve(in environment: EnvironmentValues) -> Color.Resolved {
    switch environment.colorSchemeContrast {
    case .increased: increased
    default: Color(standard).resolve(in: environment)
    }
  }

  static let groupedBackgroundSecondary = Self(
    standard: .dsGroupedBackgroundSecondary,
    increased: Color.Resolved(red: 0x24 / 255, green: 0x24 / 255, blue: 0x26 / 255)
  )
  static let groupedBackgroundTertiary = Self(
    standard: .dsGroupedBackgroundTertiary,
    increased: Color.Resolved(red: 0x36 / 255, green: 0x36 / 255, blue: 0x38 / 255)
  )
  static let separatorOpaque = Self(
    standard: .dsSeparatorOpaque,
    increased: Color.Resolved(red: 0x7C / 255, green: 0x7C / 255, blue: 0x80 / 255)
  )
  static let prominentLabel = Self(
    standard: .dsProminentLabel,
    increased: Color.Resolved(red: 0, green: 0, blue: 0)
  )
}
#endif
