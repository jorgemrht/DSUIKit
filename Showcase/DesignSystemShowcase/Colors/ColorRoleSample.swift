import Foundation
import SwiftUI

struct ColorRoleSample: Identifiable {
  let path: String
  let style: AnyShapeStyle
  let isLibraryDefault: Bool
  let isFree: Bool
  let custom: CustomThemeValue

  var id: String {
    path
  }

  func detail(in theme: ShowcaseTheme) -> LocalizedStringResource {
    switch (theme, custom) {
    case (.custom, .set):
      isFree ? .colorsOriginSetByCustomThemeUnused : .colorsOriginSetByCustomTheme
    case (.custom, .derived):
      isFree ? .colorsOriginDerivedFromCustomThemeUnused : .colorsOriginDerivedFromCustomTheme
    default:
      switch (isLibraryDefault, isFree) {
      case (true, true): .colorsOriginLibraryDefaultUnused
      case (true, false): .colorsOriginLibraryDefault
      case (false, true): .colorsOriginAppleDefaultUnused
      case (false, false): .colorsOriginAppleDefault
      }
    }
  }

  init(
    _ path: String,
    _ style: some ShapeStyle,
    library: Bool = false,
    free: Bool = false,
    custom: CustomThemeValue = .none
  ) {
    self.path = path
    self.style = AnyShapeStyle(style)
    isLibraryDefault = library
    isFree = free
    self.custom = custom
  }
}
