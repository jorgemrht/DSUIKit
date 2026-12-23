import SwiftUI

public enum DSCardVariant: Sendable, CaseIterable {
  case background
  case shadow
  case bordered
}

public struct DSCardAppearance: Sendable {
  public let background: DSAppearanceColor
  public let secondaryBackground: DSAppearanceColor
  public let border: DSAppearanceColor
  public let shadow: DSShadow

  public init(
    background: some ShapeStyle = DSBackgroundShapeStyle.dsBackground.secondary,
    secondaryBackground: some ShapeStyle = DSGroupedBackgroundShapeStyle.dsGroupedBackground.secondary,
    border: some ShapeStyle = DSSeparatorShapeStyle.dsSeparator,
    shadow: DSShadow = .raised
  ) {
    self.background = DSAppearanceColor(background)
    self.secondaryBackground = DSAppearanceColor(secondaryBackground)
    self.border = DSAppearanceColor(border)
    self.shadow = shadow
  }

  public static let `default` = Self()
  public static let grouped = Self(background: DSGroupedBackgroundShapeStyle.dsGroupedBackground.secondary)

  public static func tinted(_ color: some ShapeStyle) -> Self {
    Self(background: color, secondaryBackground: color)
  }

  func backgroundColor(for variant: DSCardVariant) -> DSAppearanceColor {
    variant == .background ? background : secondaryBackground
  }

  func borderColor(for variant: DSCardVariant, showsBorder: Bool) -> DSAppearanceColor? {
    variant == .bordered || showsBorder ? border : nil
  }

  func shadow(for variant: DSCardVariant) -> DSShadow? {
    variant == .shadow ? shadow : nil
  }
}
