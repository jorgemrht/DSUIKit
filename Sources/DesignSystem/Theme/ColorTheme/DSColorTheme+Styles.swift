import SwiftUI

public extension DSColorTheme {
  func label(_ style: some ShapeStyle) -> Self {
    setting(\.labelStyle, to: style)
  }

  func labelSecondary(_ style: some ShapeStyle) -> Self {
    setting(\.labelSecondaryStyle, to: style)
  }

  func labelTertiary(_ style: some ShapeStyle) -> Self {
    setting(\.labelTertiaryStyle, to: style)
  }

  func labelQuaternary(_ style: some ShapeStyle) -> Self {
    setting(\.labelQuaternaryStyle, to: style)
  }

  func labelQuinary(_ style: some ShapeStyle) -> Self {
    setting(\.labelQuinaryStyle, to: style)
  }

  func placeholder(_ style: some ShapeStyle) -> Self {
    setting(\.placeholderStyle, to: style)
  }

  func link(_ style: some ShapeStyle) -> Self {
    setting(\.linkStyle, to: style)
  }

  func background(_ style: some ShapeStyle) -> Self {
    setting(\.backgroundStyle, to: style)
  }

  func backgroundSecondary(_ style: some ShapeStyle) -> Self {
    setting(\.backgroundSecondaryStyle, to: style)
  }

  func backgroundTertiary(_ style: some ShapeStyle) -> Self {
    setting(\.backgroundTertiaryStyle, to: style)
  }

  func fill(_ style: some ShapeStyle) -> Self {
    setting(\.fillStyle, to: style)
  }

  func fillSecondary(_ style: some ShapeStyle) -> Self {
    setting(\.fillSecondaryStyle, to: style)
  }

  func fillTertiary(_ style: some ShapeStyle) -> Self {
    setting(\.fillTertiaryStyle, to: style)
  }

  func fillQuaternary(_ style: some ShapeStyle) -> Self {
    setting(\.fillQuaternaryStyle, to: style)
  }

  func fillQuinary(_ style: some ShapeStyle) -> Self {
    setting(\.fillQuinaryStyle, to: style)
  }

  func separator(_ style: some ShapeStyle) -> Self {
    setting(\.separatorStyle, to: style)
  }

  private func setting(_ keyPath: WritableKeyPath<Self, DSThemeStyle>, to style: some ShapeStyle) -> Self {
    var theme = self
    theme[keyPath: keyPath] = DSThemeStyle(style)
    return theme
  }
}
