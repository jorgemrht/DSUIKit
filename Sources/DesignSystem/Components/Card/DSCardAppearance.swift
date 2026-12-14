import SwiftUI

public enum DSCardVariant: Sendable, CaseIterable {
  case filled
  case elevated
  case bordered
  case glass
}

public struct DSCardAppearance: Sendable {
  public let filledContainer: DSAppearanceColor
  public let container: DSAppearanceColor
  public let border: DSAppearanceColor
  public let shadow: DSShadow

  public init(
    filledContainer: some ShapeStyle,
    container: some ShapeStyle,
    border: some ShapeStyle,
    shadow: DSShadow = .raised
  ) {
    self.filledContainer = DSAppearanceColor(filledContainer)
    self.container = DSAppearanceColor(container)
    self.border = DSAppearanceColor(border)
    self.shadow = shadow
  }

  public static let `default` = tinted(.dsBackground.secondary)
  public static let grouped = tinted(.dsGroupedBackground.secondary)

  public static func tinted(_ color: some ShapeStyle) -> Self {
    Self(
      filledContainer: color,
      container: .dsGroupedBackground.secondary,
      border: .dsSeparator
    )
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
