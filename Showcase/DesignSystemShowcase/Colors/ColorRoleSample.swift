import dsUIkit
import Foundation
import SwiftUI

struct ColorRoleSample: Identifiable {
  let path: String
  let style: AnyShapeStyle
  let isLibraryDefault: Bool
  let isUnusedByComponents: Bool
  let custom: CustomThemeValue

  var id: String {
    path
  }

  private static func custom(for path: String) -> CustomThemeValue {
    let key = String(path.dropFirst())
    if DSColorTheme.customPalette[key] != nil {
      return .set
    }
    let backgroundSuffix = ".background"
    if key.hasSuffix(backgroundSuffix),
       DSColorTheme.customPalette[String(key.dropLast(backgroundSuffix.count))] != nil {
      return .derived
    }
    return .none
  }

  func detail(in theme: ShowcaseTheme) -> LocalizedStringResource {
    switch (theme, custom) {
    case (.custom, .set):
      isUnusedByComponents ? .colorsOriginSetByCustomThemeUnused : .colorsOriginSetByCustomTheme
    case (.custom, .derived):
      isUnusedByComponents ? .colorsOriginDerivedFromCustomThemeUnused : .colorsOriginDerivedFromCustomTheme
    default:
      switch (isLibraryDefault, isUnusedByComponents) {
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
    unused: Bool = false
  ) {
    self.path = path
    self.style = AnyShapeStyle(style)
    isLibraryDefault = library
    isUnusedByComponents = unused
    custom = Self.custom(for: path)
  }
}
