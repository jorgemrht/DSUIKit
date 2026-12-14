@testable import dsUIkit
import SwiftUI
import Testing

struct ToggleStateCase {
  let isOn: Bool
  let isEnabled: Bool
  let track: String
  let thumb: String
  let outline: String
}

struct SwitchThumbCase {
  let scale: CGFloat
  let isPressed: Bool
  let width: CGFloat
  let height: CGFloat
  let inset: CGFloat
}

struct ToggleModelTests {
  private let defaultAppearance = DSToggleAppearance.default

  @Test func `variants list every case`() {
    #expect(DSToggleVariant.allCases == [.switch, .checkbox])
  }

  @Test(arguments: [
    ToggleStateCase(
      isOn: true,
      isEnabled: true,
      track: "dsAccent",
      thumb: "dsAccent.prominentLabel",
      outline: "none"
    ),
    ToggleStateCase(
      isOn: false,
      isEnabled: true,
      track: "dsLabel.tertiary",
      thumb: "dsAccent.prominentLabel",
      outline: "none"
    ),
    ToggleStateCase(
      isOn: true,
      isEnabled: false,
      track: "dsAccent",
      thumb: "dsAccent.prominentLabel",
      outline: "none"
    ),
    ToggleStateCase(
      isOn: false,
      isEnabled: false,
      track: "dsLabel.tertiary",
      thumb: "dsAccent.prominentLabel",
      outline: "none"
    )
  ])
  func `default appearance paints every state with its roles`(scenario: ToggleStateCase) {
    #expect(described(defaultAppearance.trackColor(isOn: scenario.isOn, isEnabled: scenario.isEnabled)) == scenario
      .track)
    #expect(described(defaultAppearance.thumbColor(isOn: scenario.isOn, isEnabled: scenario.isEnabled)) == scenario
      .thumb)
    #expect(described(defaultAppearance.outlineColor(isOn: scenario.isOn, isEnabled: scenario.isEnabled)) == scenario
      .outline)
  }

  @Test(arguments: [
    (true, "dsLabel"),
    (false, "dsLabel.tertiary")
  ])
  func `label turns tertiary when disabled`(isEnabled: Bool, expected: String) {
    #expect(described(defaultAppearance.labelColor(isEnabled: isEnabled)) == expected)
  }

  @Test func `the initializer keeps every disabled color it is given`() throws {
    let custom = DSToggleAppearance(
      onTrack: .red,
      onThumb: .white,
      offTrack: .gray,
      offThumb: .white,
      offBorder: .black,
      label: .primary,
      disabledOnTrack: .pink,
      disabledOnThumb: .mint,
      disabledOffTrack: .teal,
      disabledOffThumb: .cyan,
      disabledOffBorder: .indigo,
      disabledLabel: .brown,
      disabledCheckmark: .orange
    )
    #expect(try rgba(custom.trackColor(isOn: true, isEnabled: false)) == rgba(.pink))
    #expect(try rgba(custom.thumbColor(isOn: true, isEnabled: false)) == rgba(.mint))
    #expect(try rgba(custom.trackColor(isOn: false, isEnabled: false)) == rgba(.teal))
    #expect(try rgba(custom.thumbColor(isOn: false, isEnabled: false)) == rgba(.cyan))
    #expect(try rgba(custom.outlineColor(isOn: false, isEnabled: false)) == rgba(.indigo))
    #expect(try rgba(custom.outlineColor(isOn: false, isEnabled: true)) == rgba(.black))
    #expect(try rgba(custom.labelColor(isEnabled: false)) == rgba(.brown))
    #expect(try rgba(custom.checkmarkColor(isEnabled: false)) == rgba(.orange))
    #expect(DSToggleControlState(isOn: true, isPressed: false, isEnabled: false, appearance: custom, scale: 1)
      .opacity == 1)
  }

  @Test func `an explicit disabled color is drawn as given and only the defaulted parts are dimmed`() {
    let custom = DSToggleAppearance(
      onTrack: .dsSuccess,
      onThumb: .dsInverseLabel,
      offTrack: .dsFill,
      offThumb: literalColor,
      offBorder: .dsSeparator.opaque,
      label: .dsLabel,
      disabledOnTrack: .dsError
    )
    #expect(described(custom.trackColor(isOn: true, isEnabled: false)) == "dsError")
    #expect(described(custom.thumbColor(isOn: true, isEnabled: false)) == "dsInverseLabel@0.50")
    #expect(described(custom.trackColor(isOn: false, isEnabled: false)) == "dsFill@0.50")
    #expect(described(custom.thumbColor(isOn: false, isEnabled: false)) == "color(#8040FFFF)@0.50")
    #expect(described(custom.outlineColor(isOn: false, isEnabled: false)) == "dsSeparator.opaque@0.50")
    #expect(DSToggleControlState(isOn: true, isPressed: false, isEnabled: false, appearance: custom, scale: 1)
      .opacity == 1)
  }

  @Test func `the disabled colors default to the enabled colors the caller passes`() {
    let custom = DSToggleAppearance(
      onTrack: .dsSuccess,
      onThumb: .dsInverseLabel,
      offTrack: .dsFill,
      offThumb: literalColor,
      offBorder: .dsSeparator.opaque,
      label: .dsLabel.secondary
    )
    #expect(described(custom.trackColor(isOn: true, isEnabled: false)) == "dsSuccess")
    #expect(described(custom.thumbColor(isOn: true, isEnabled: false)) == "dsInverseLabel")
    #expect(described(custom.trackColor(isOn: false, isEnabled: false)) == "dsFill")
    #expect(described(custom.thumbColor(isOn: false, isEnabled: false)) == "color(#8040FFFF)")
    #expect(described(custom.outlineColor(isOn: false, isEnabled: false)) == "dsSeparator.opaque")
    #expect(described(custom.labelColor(isEnabled: false)) == "dsLabel.tertiary")
  }

  @Test(arguments: [
    (true, 1.0),
    (false, 0.5)
  ])
  func `an unavailable control is drawn at half opacity`(isEnabled: Bool, expected: Double) {
    let state = DSToggleControlState(
      isOn: true,
      isPressed: false,
      isEnabled: isEnabled,
      appearance: defaultAppearance,
      scale: 1
    )
    #expect(state.opacity == expected)
  }

  @Test(arguments: [(CGFloat(1), CGFloat(22), CGFloat(2)), (2, 44, 4)])
  func `the checkbox is a 22 point square with a 1.5 point border`(scale: CGFloat, side: CGFloat, checkmark: CGFloat) {
    let metrics = DSCheckboxMetrics(scale: scale)
    #expect(metrics.side == side)
    #expect(metrics.checkmarkWidth == checkmark)
    #expect(DSCheckboxMetrics.borderWidth == 1.5)
  }

  @Test(arguments: [
    SwitchThumbCase(scale: 1, isPressed: false, width: 38, height: 24, inset: 2),
    SwitchThumbCase(scale: 1, isPressed: true, width: 58, height: 38, inset: 2),
    SwitchThumbCase(scale: 2, isPressed: false, width: 76, height: 48, inset: 4),
    SwitchThumbCase(scale: 2, isPressed: true, width: 116, height: 76, inset: 4)
  ])
  func `the thumb is a capsule that grows into glass while pressed`(scenario: SwitchThumbCase) {
    let metrics = DSSwitchMetrics(scale: scenario.scale)
    #expect(metrics.thumbSize(isPressed: scenario.isPressed) == CGSize(width: scenario.width, height: scenario.height))
    #expect(metrics.thumbInset == scenario.inset)
  }

  @Test(arguments: [
    (true, true, true),
    (true, false, false),
    (false, true, false),
    (false, false, false)
  ])
  func `only an enabled pressed switch shows the glass thumb`(isPressed: Bool, isEnabled: Bool, expected: Bool) {
    let state = DSToggleControlState(
      isOn: true,
      isPressed: isPressed,
      isEnabled: isEnabled,
      appearance: defaultAppearance,
      scale: 1
    )
    #if os(visionOS)
    #expect(!state.showsGlassThumb)
    #else
    #expect(state.showsGlassThumb == expected)
    #endif
  }

  @Test(arguments: [
    (true, "dsAccent.prominentLabel"),
    (false, "dsAccent.prominentLabel")
  ])
  func `the check mark keeps the prominent label`(isEnabled: Bool, expected: String) {
    #expect(described(defaultAppearance.checkmarkColor(isEnabled: isEnabled)) == expected)
  }

  @Test func `a custom check mark is dimmed only when the caller sets a disabled color`() {
    let custom = DSToggleAppearance(
      onTrack: .dsSuccess,
      onThumb: .dsInverseLabel,
      offTrack: .dsFill,
      offThumb: .dsInverseLabel,
      offBorder: .clear,
      label: .dsLabel,
      disabledOnTrack: .dsError,
      checkmark: .dsInverseLabel
    )
    #expect(described(custom.checkmarkColor(isEnabled: true)) == "dsInverseLabel")
    #expect(described(custom.checkmarkColor(isEnabled: false)) == "dsInverseLabel@0.50")
  }

  @Test(arguments: [
    (CGFloat(1), CGFloat(64), CGFloat(28)),
    (CGFloat(1.5), CGFloat(96), CGFloat(42)),
    (CGFloat(2), CGFloat(128), CGFloat(56))
  ])
  func `the track scales with dynamic type`(scale: CGFloat, width: CGFloat, height: CGFloat) {
    let metrics = DSSwitchMetrics(scale: scale)
    #expect(metrics.trackWidth == width)
    #expect(metrics.trackHeight == height)
  }
}
