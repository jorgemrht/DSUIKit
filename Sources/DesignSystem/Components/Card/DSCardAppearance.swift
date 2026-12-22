import SwiftUI

public enum DSCardVariant: Sendable, CaseIterable {
  case filled
  case elevated
  case bordered
}

public struct DSCardAppearance: Sendable {
  public let filledContainer: DSAppearanceColor
  public let container: DSAppearanceColor
  public let border: DSAppearanceColor
  public let shadow: DSShadow

  public init(
    filledContainer: some ShapeStyle = DSBackgroundShapeStyle.dsBackground.secondary,
    container: some ShapeStyle = DSGroupedBackgroundShapeStyle.dsGroupedBackground.secondary,
    border: some ShapeStyle = DSSeparatorShapeStyle.dsSeparator,
    shadow: DSShadow = .raised
  ) {
    self.filledContainer = DSAppearanceColor(filledContainer)
    self.container = DSAppearanceColor(container)
    self.border = DSAppearanceColor(border)
    self.shadow = shadow
  }

  public static let `default` = Self()
  public static let grouped = Self(filledContainer: DSGroupedBackgroundShapeStyle.dsGroupedBackground.secondary)

  public static func tinted(_ color: some ShapeStyle) -> Self {
    Self(filledContainer: color, container: color)
  }

  func containerColor(for variant: DSCardVariant) -> DSAppearanceColor {
    variant == .filled ? filledContainer : container
  }

  func borderColor(for variant: DSCardVariant, showsBorder: Bool) -> DSAppearanceColor? {
    variant == .bordered || showsBorder ? border : nil
  }

  func shadow(for variant: DSCardVariant) -> DSShadow? {
    variant == .elevated ? shadow : nil
  }
}
