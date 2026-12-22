import SwiftUI

struct DSOnTintShapeStyle: ShapeStyle {
  let family: DSColorFamily?
  let color: Color?

  init(tint: some ShapeStyle) {
    family = DSColorFamily(tint: tint)
    color = DSAppearanceColor(tint).color
  }

  /// Whether the theme sets this color for the tint's family, or the tint is a color of the app's own.
  func isSet(in colors: DSColorTheme) -> Bool {
    if let family {
      return colors.colors(of: family).prominentLabel != nil
    }
    return color != nil
  }

  func resolve(in environment: EnvironmentValues) -> Color.Resolved {
    if let family, isSet(in: environment.dsTheme.colors) {
      return DSColorFamilyShapeStyle(family: family, member: .prominentLabel).resolve(in: environment)
    }
    guard let color else {
      return DSColorFamilyShapeStyle.dsAccent.prominentLabel.resolve(in: environment)
    }
    let contrasting: Color = Self.prefersBlack(on: color.resolve(in: environment)) ? .black : .white
    return contrasting.resolve(in: environment)
  }

  static func prefersBlack(on background: Color.Resolved) -> Bool {
    let luminance = 0.2126 * background.linearRed + 0.7152 * background.linearGreen + 0.0722 * background.linearBlue
    return (luminance + 0.05) / 0.05 > 1.05 / (luminance + 0.05)
  }
}
