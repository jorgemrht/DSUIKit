@testable import dsUIkit
import SwiftUI
import Testing

struct ButtonMetric: CustomTestStringConvertible {
  let name: String
  let value: @Sendable (DSButtonSize) -> CGFloat

  var testDescription: String {
    name
  }
}

struct DynamicTypeCase {
  let scale: CGFloat
  let multiplier: CGFloat
}

struct ButtonModelTests {
  @Test(arguments: [
    (ControlSize.mini, DSButtonSize.small),
    (ControlSize.small, DSButtonSize.small),
    (ControlSize.regular, DSButtonSize.medium),
    (ControlSize.large, DSButtonSize.large),
    (ControlSize.extraLarge, DSButtonSize.large)
  ])
  func `control size maps to the matching button size`(controlSize: ControlSize, expected: DSButtonSize) {
    #expect(DSButtonSize(controlSize) == expected)
  }

  @Test func `button sizes go from small to large`() {
    #expect(DSButtonSize.allCases == [.small, .medium, .large])
  }

  @Test(arguments: [
    ButtonMetric(name: "min height") { $0.minHeight },
    ButtonMetric(name: "horizontal padding") { $0.horizontalPadding },
    ButtonMetric(name: "icon button diameter") { $0.iconButtonDiameter },
    ButtonMetric(name: "glass icon diameter") { $0.glassIconDiameter },
    ButtonMetric(name: "FAB diameter") { $0.fabDiameter }
  ])
  func `button sizes grow with every metric`(metric: ButtonMetric) {
    let values = DSButtonSize.allCases.map(metric.value)
    #expect(values == values.sorted())
    #expect(Set(values).count == values.count)
  }

  #if os(iOS)
  @Test(arguments: [
    (DSButtonSize.small, CGFloat(28), CGFloat(44), CGFloat(10), Font.subheadline),
    (DSButtonSize.medium, CGFloat(34), CGFloat(44), CGFloat(12), Font.body),
    (DSButtonSize.large, CGFloat(50), CGFloat(50), CGFloat(20), Font.body)
  ])
  func `buttons draw the kit sizes and keep a 44 point hit target`(
    size: DSButtonSize,
    height: CGFloat,
    hitTarget: CGFloat,
    padding: CGFloat,
    font: Font
  ) {
    #expect(size.minHeight == height)
    #expect(size.iconButtonDiameter == height)
    #expect(size.hitTarget == hitTarget)
    #expect(size.horizontalPadding == padding)
    #expect(size.labelFont == font)
    #expect(size.iconButtonFont == font)
  }
  #endif

  #if os(iOS)
  @Test(arguments: [
    (DSButtonSize.small, CGFloat(34), Font.subheadline),
    (DSButtonSize.medium, CGFloat(44), Font.body),
    (DSButtonSize.large, CGFloat(50), Font.title3)
  ])
  func `glass icon buttons draw the kit sizes`(size: DSButtonSize, diameter: CGFloat, font: Font) {
    #expect(size.glassIconDiameter == diameter)
    #expect(size.glassIconFont == font)
    #expect(DSCircularVariant.glassIcon.diameter(for: size, scaledBy: 1) == diameter)
  }
  #else
  @Test(arguments: [
    (DSButtonSize.small, Font.body),
    (DSButtonSize.medium, Font.title3),
    (DSButtonSize.large, Font.title2)
  ])
  func `glass icon buttons keep the platform size`(size: DSButtonSize, font: Font) {
    #expect(size.glassIconDiameter >= .controlSizeS)
    #expect(size.glassIconFont == font)
    #expect(DSCircularVariant.glassIcon.diameter(for: size, scaledBy: 1) == size.glassIconDiameter)
  }
  #endif

  @Test(arguments: [
    (CGRect(x: 0, y: 0, width: 28, height: 28), CGRect(x: -8, y: -8, width: 44, height: 44)),
    (CGRect(x: 0, y: 0, width: 120, height: 34), CGRect(x: 0, y: -5, width: 120, height: 44)),
    (CGRect(x: 0, y: 0, width: 120, height: 50), CGRect(x: 0, y: 0, width: 120, height: 50))
  ])
  func `the hit target grows around a small button without taking layout space`(drawn: CGRect, hit: CGRect) {
    #expect(DSHitTargetShape(minimum: 44).path(in: drawn).boundingRect == hit)
  }

  @Test(arguments: [
    (DSIconButtonProminence.plain, DSButtonAppearance.destructivePlain),
    (DSIconButtonProminence.bordered, DSButtonAppearance.destructiveSecondary),
    (DSIconButtonProminence.primary, DSButtonAppearance.destructivePrimary)
  ])
  func `a destructive icon button paints with the error family`(
    prominence: DSIconButtonProminence,
    expected: DSButtonAppearance
  ) {
    #expect(
      ButtonStateColorReport.lines(for: prominence.appearance(isDestructive: true))
        == ButtonStateColorReport.lines(for: expected)
    )
  }

  @Test(arguments: [
    (DSIconButtonProminence.plain, "dsError", "none"),
    (DSIconButtonProminence.bordered, "dsError", "none"),
    (DSIconButtonProminence.primary, "dsError.prominentLabel", "dsError")
  ])
  func `a destructive glass icon button paints with the error family`(
    prominence: DSIconButtonProminence,
    foreground: String,
    tint: String
  ) {
    let appearance = prominence.glassAppearance(isDestructive: true)
    #expect(described(appearance.foreground) == foreground)
    #expect(appearance.background.map(described) ?? "none" == tint)
  }

  @Test(arguments: DSButtonSize.allCases, [
    DynamicTypeCase(scale: 0.5, multiplier: 1),
    DynamicTypeCase(scale: 1, multiplier: 1),
    DynamicTypeCase(scale: 2, multiplier: 2),
    DynamicTypeCase(scale: 3, multiplier: 3)
  ])
  func `dynamic type only ever grows the circular buttons`(size: DSButtonSize, scenario: DynamicTypeCase) {
    #expect(DSCircularVariant.icon.diameter(for: size, scaledBy: scenario.scale) == size.minHeight * scenario
      .multiplier)
    #expect(DSCircularVariant.fab.diameter(for: size, scaledBy: scenario.scale) == size.fabDiameter * scenario
      .multiplier)
  }

  @Test(arguments: DSButtonSize.allCases)
  func `circular kinds keep a FAB at least as large as the icon button`(size: DSButtonSize) {
    let fab = DSCircularVariant.fab.diameter(for: size, scaledBy: 1)
    let icon = DSCircularVariant.icon.diameter(for: size, scaledBy: 1)
    #expect(fab >= icon)
  }

  @Test(arguments: [
    (DSButtonHierarchy.primary, DSButtonAppearance.primary),
    (DSButtonHierarchy.secondary, DSButtonAppearance.secondary),
    (DSButtonHierarchy.bordered, DSButtonAppearance.bordered),
    (DSButtonHierarchy.tertiary, DSButtonAppearance.tertiary)
  ])
  func `hierarchies resolve their own appearance`(hierarchy: DSButtonHierarchy, expected: DSButtonAppearance) {
    #expect(
      ButtonStateColorReport.lines(for: hierarchy.appearance(isDestructive: false))
        == ButtonStateColorReport.lines(for: expected)
    )
  }

  @Test(arguments: [
    (DSButtonHierarchy.primary, DSButtonAppearance.destructivePrimary),
    (DSButtonHierarchy.secondary, DSButtonAppearance.destructiveSecondary),
    (DSButtonHierarchy.bordered, DSButtonAppearance.destructiveBordered),
    (DSButtonHierarchy.tertiary, DSButtonAppearance.destructiveTertiary)
  ])
  func `destructive hierarchies resolve their own appearance and differ from the regular ones`(
    hierarchy: DSButtonHierarchy,
    expected: DSButtonAppearance
  ) {
    let resolved = ButtonStateColorReport.lines(for: hierarchy.appearance(isDestructive: true))
    #expect(resolved == ButtonStateColorReport.lines(for: expected))
    #expect(resolved != ButtonStateColorReport.lines(for: hierarchy.appearance(isDestructive: false)))
  }

  @Test(arguments: [
    (DSButtonAppearance.destructivePrimary.background, "dsError"),
    (DSButtonAppearance.destructivePrimary.foreground, "dsError.prominentLabel"),
    (DSButtonAppearance.destructiveSecondary.background, "dsError.background"),
    (DSButtonAppearance.destructiveSecondary.foreground, "dsError"),
    (DSButtonAppearance.destructiveBordered.border, "dsError"),
    (DSButtonAppearance.destructiveTertiary.foreground, "dsError")
  ])
  func `destructive appearances use the error family`(color: DSAppearanceColor?, expected: String) {
    #expect(color.map(described) == expected)
  }

  @Test func `icon prominence and fab variants cover every case`() {
    #expect(DSIconButtonProminence.allCases == [.plain, .bordered, .primary])
    #expect(DSFABButtonVariant.allCases == [.primaryContainer, .secondaryContainer, .tertiaryContainer])
  }

  @Test func `only the bordered and primary icon buttons have a background`() {
    #expect(DSIconButtonProminence.plain.appearance(isDestructive: false).background == nil)
    #expect(DSIconButtonProminence.bordered.appearance(isDestructive: false).background != nil)
    #expect(DSIconButtonProminence.bordered.appearance(isDestructive: false).border == nil)
    #expect(DSIconButtonProminence.primary.appearance(isDestructive: false).background != nil)
  }

  @Test(arguments: DSFABButtonVariant.allCases)
  func `every fab variant has a background`(variant: DSFABButtonVariant) {
    #expect(variant.appearance.background != nil)
  }

  @Test func `visual state follows enabled pressed and disabled`() {
    let appearance = DSButtonAppearance.primary
    let enabled = appearance.visualState(isEnabled: true, isPressed: false)
    let pressed = appearance.visualState(isEnabled: true, isPressed: true)
    let disabled = appearance.visualState(isEnabled: false, isPressed: false)
    let disabledPressed = appearance.visualState(isEnabled: false, isPressed: true)

    #expect(described(enabled.overlay) == "none")
    #expect(described(pressed.overlay) == "dsAccent.prominentLabel@0.10")
    #expect(described(disabled.overlay) == "none")
    #expect(described(disabledPressed.overlay) == "none")
    #expect(described(disabled.foreground) == "dsLabel.tertiary")
    #expect(described(disabledPressed.foreground) == "dsLabel.tertiary")
  }

  @Test func `border width is one point only when a border exists`() {
    let bordered = DSButtonAppearance.bordered.visualState(isEnabled: true, isPressed: false)
    let filled = DSButtonAppearance.primary.visualState(isEnabled: true, isPressed: false)
    #expect(bordered.borderWidth == 1)
    #expect(filled.borderWidth == 0)
  }

  @Test func `text appearances dim the label while pressed`() {
    let normal = DSButtonAppearance.tertiary.visualState(isEnabled: true, isPressed: false)
    let pressed = DSButtonAppearance.tertiary.visualState(isEnabled: true, isPressed: true)
    #expect(described(normal.foreground) == "dsAccent")
    #expect(described(pressed.foreground) == "dsAccent@0.70")
    #expect(described(pressed.overlay) == "none")
  }

  @Test func `appearance initializer applies the documented defaults`() {
    let appearance = DSButtonAppearance(foreground: .red, background: .blue, pressedOverlay: .red)
    #expect(appearance.pressedOverlayOpacity == 0.10)
    #expect(appearance.pressedForeground == nil)
    #expect(appearance.border == nil)
    #expect(appearance.disabledBorder == nil)
    #expect(described(appearance.disabledForeground) == "dsLabel.tertiary")
    #expect(appearance.disabledBackground.map(described) == "dsFill.quaternary")
    #expect(described(DSButtonAppearance.disabledBorder) == "dsSeparator")
  }

  @Test func `floating shadow is offset below the button`() {
    let shadow = DSShadow.floating
    #expect(shadow.x == 0)
    #expect(shadow.y == 4)
    #expect(shadow.radius == 10)
    #expect(DSShadow(color: .black, radius: 3, y: 1).x == 0)
  }
}
