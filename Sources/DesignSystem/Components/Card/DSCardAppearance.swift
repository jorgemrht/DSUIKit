import SwiftUI

public enum DSCardVariant: Sendable, CaseIterable {
  case filled
  case elevated
  case outlined
}

public struct DSCardAppearance: Sendable {
  public let filledContainer: DSAppearanceColor
  public let container: DSAppearanceColor
  public let outline: DSAppearanceColor
  public let shadow: DSShadow

  public init(
    filledContainer: some ShapeStyle,
    container: some ShapeStyle,
    outline: some ShapeStyle,
    shadow: DSShadow = .raised
  ) {
    self.filledContainer = DSAppearanceColor(filledContainer)
    self.container = DSAppearanceColor(container)
    self.outline = DSAppearanceColor(outline)
    self.shadow = shadow
  }

  public static let standard = tinted(.dsBackground.secondary)
  public static let grouped = tinted(.dsGroupedBackground.secondary)

  public static func tinted(_ color: some ShapeStyle) -> Self {
    Self(
      filledContainer: color,
      container: .dsGroupedBackground.secondary,
      outline: .dsSeparator
    )
  }

  func containerColor(for variant: DSCardVariant) -> DSAppearanceColor {
    variant == .filled ? filledContainer : container
  }

  func outlineColor(for variant: DSCardVariant) -> DSAppearanceColor? {
    variant == .outlined ? outline : nil
  }

  func shadow(for variant: DSCardVariant) -> DSShadow? {
    variant == .elevated ? shadow : nil
  }
}
