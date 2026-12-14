import SwiftUI

public struct DSProgressAppearance: Sendable {
  public let indicator: DSAppearanceColor
  public let track: DSAppearanceColor
  public let label: DSAppearanceColor
  public let value: DSAppearanceColor
  public let spinner: DSAppearanceColor
  public let spinnerLabel: DSAppearanceColor

  public init(
    indicator: some ShapeStyle,
    track: some ShapeStyle,
    label: some ShapeStyle,
    value: some ShapeStyle,
    spinner: some ShapeStyle = .dsLabel.secondary,
    spinnerLabel: some ShapeStyle = .dsLabel.secondary
  ) {
    self.indicator = DSAppearanceColor(indicator)
    self.track = DSAppearanceColor(track)
    self.label = DSAppearanceColor(label)
    self.value = DSAppearanceColor(value)
    self.spinner = DSAppearanceColor(spinner)
    self.spinnerLabel = DSAppearanceColor(spinnerLabel)
  }

  public static let `default` = Self(
    indicator: .dsAccent,
    track: .dsFill,
    label: .dsLabel,
    value: .dsLabel.secondary
  )

  public static func tinted(_ color: some ShapeStyle) -> Self {
    Self(
      indicator: color,
      track: .dsFill,
      label: .dsLabel,
      value: .dsLabel.secondary,
      spinner: color
    )
  }

  func labelColor(isSpinner: Bool) -> DSAppearanceColor {
    isSpinner ? spinnerLabel : label
  }
}
