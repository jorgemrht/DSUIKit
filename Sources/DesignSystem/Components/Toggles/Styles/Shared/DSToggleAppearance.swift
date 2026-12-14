import SwiftUI

public struct DSToggleAppearance: Sendable {
  public let onTrack: DSAppearanceColor
  public let onThumb: DSAppearanceColor
  public let offTrack: DSAppearanceColor
  public let offThumb: DSAppearanceColor
  public let offBorder: DSAppearanceColor
  public let label: DSAppearanceColor
  public let disabledOnTrack: DSAppearanceColor
  public let disabledOnThumb: DSAppearanceColor
  public let disabledOffTrack: DSAppearanceColor
  public let disabledOffThumb: DSAppearanceColor
  public let disabledOffBorder: DSAppearanceColor
  public let disabledLabel: DSAppearanceColor
  public let checkmark: DSAppearanceColor
  public let disabledCheckmark: DSAppearanceColor
  let disabledControlOpacity: Double

  public init(
    onTrack: some ShapeStyle,
    onThumb: some ShapeStyle,
    offTrack: some ShapeStyle,
    offThumb: some ShapeStyle,
    offBorder: some ShapeStyle,
    label: some ShapeStyle,
    disabledOnTrack: any ShapeStyle? = nil,
    disabledOnThumb: any ShapeStyle? = nil,
    disabledOffTrack: any ShapeStyle? = nil,
    disabledOffThumb: any ShapeStyle? = nil,
    disabledOffBorder: any ShapeStyle? = nil,
    disabledLabel: some ShapeStyle = .dsLabel.tertiary,
    checkmark: some ShapeStyle = .dsAccent.prominentLabel,
    disabledCheckmark: any ShapeStyle? = nil
  ) {
    self.onTrack = DSAppearanceColor(onTrack)
    self.onThumb = DSAppearanceColor(onThumb)
    self.offTrack = DSAppearanceColor(offTrack)
    self.offThumb = DSAppearanceColor(offThumb)
    self.offBorder = DSAppearanceColor(offBorder)
    self.label = DSAppearanceColor(label)
    self.checkmark = DSAppearanceColor(checkmark)
    let disabledColors = [
      disabledOnTrack, disabledOnThumb, disabledOffTrack, disabledOffThumb, disabledOffBorder, disabledCheckmark
    ]
    let dimsControl = disabledColors.allSatisfy { $0 == nil }
    let controlOpacity = dimsControl ? Double.opacityDisabledControl : 1
    let partOpacity = dimsControl ? 1 : Double.opacityDisabledControl
    func disabled(_ explicit: any ShapeStyle?, enabled: DSAppearanceColor) -> DSAppearanceColor {
      explicit.map { DSAppearanceColor($0) } ?? DSAppearanceColor(enabled, opacity: partOpacity)
    }
    self.disabledOnTrack = disabled(disabledOnTrack, enabled: self.onTrack)
    self.disabledOnThumb = disabled(disabledOnThumb, enabled: self.onThumb)
    self.disabledOffTrack = disabled(disabledOffTrack, enabled: self.offTrack)
    self.disabledOffThumb = disabled(disabledOffThumb, enabled: self.offThumb)
    self.disabledOffBorder = disabled(disabledOffBorder, enabled: self.offBorder)
    self.disabledCheckmark = disabled(disabledCheckmark, enabled: self.checkmark)
    disabledControlOpacity = controlOpacity
    self.disabledLabel = DSAppearanceColor(disabledLabel)
  }

  public static let `default` = tinted(.dsAccent)

  public static func tinted(_ color: some ShapeStyle) -> Self {
    Self(
      onTrack: color,
      onThumb: .dsAccent.prominentLabel,
      offTrack: .dsLabel.tertiary,
      offThumb: .dsAccent.prominentLabel,
      offBorder: .clear,
      label: .dsLabel
    )
  }

  func trackColor(isOn: Bool, isEnabled: Bool) -> DSAppearanceColor {
    switch (isOn, isEnabled) {
    case (true, true): onTrack
    case (true, false): disabledOnTrack
    case (false, true): offTrack
    case (false, false): disabledOffTrack
    }
  }

  func thumbColor(isOn: Bool, isEnabled: Bool) -> DSAppearanceColor {
    switch (isOn, isEnabled) {
    case (true, true): onThumb
    case (true, false): disabledOnThumb
    case (false, true): offThumb
    case (false, false): disabledOffThumb
    }
  }

  func outlineColor(isOn: Bool, isEnabled: Bool) -> DSAppearanceColor {
    guard !isOn else { return .clear }
    return isEnabled ? offBorder : disabledOffBorder
  }

  func checkmarkColor(isEnabled: Bool) -> DSAppearanceColor {
    isEnabled ? checkmark : disabledCheckmark
  }

  func labelColor(isEnabled: Bool) -> DSAppearanceColor {
    isEnabled ? label : disabledLabel
  }
}
