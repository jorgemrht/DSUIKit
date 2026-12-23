@testable import DSUIKit
import SwiftUI
import Testing

struct TintCase: Sendable {
  let tint: DSColorFamily?
  let role: ButtonRole?
  let expected: DSColorFamily
}

@MainActor
struct ButtonStyleTests {
  @Test(arguments: [
    (DSButtonHierarchy.tertiary, DSButtonKind.borderless, DSButtonKind.glass),
    (.secondary, .bordered, .glass),
    (.primary, .prominent, .glassProminent)
  ])
  func `a hierarchy picks Apple's button style`(
    hierarchy: DSButtonHierarchy,
    kind: DSButtonKind,
    glassKind: DSButtonKind
  ) {
    #expect(hierarchy.kind == kind)
    #expect(hierarchy.glassKind == glassKind)
  }

  @Test func `text button styles use Apple's styles`() {
    #expect(DSButtonStyle.dsPrimary.kind == .prominent)
    #expect(DSButtonStyle.dsSecondary.kind == .bordered)
    #expect(DSButtonStyle.dsTertiary.kind == .borderless)
    #expect(DSButtonStyle.dsGlass.kind == .glass)
    #expect(DSButtonStyle.dsGlassProminent.kind == .glassProminent)
  }

  @Test func `icon styles draw only the icon`() {
    #expect(DSButtonStyle.dsIcon.isIconOnly)
    #expect(DSButtonStyle.dsGlassIcon.isIconOnly)
    #expect(DSButtonStyle.dsIcon(hierarchy: .primary).isIconOnly)
    #expect(DSButtonStyle.dsGlassIcon(hierarchy: .primary).isIconOnly)
    #expect(!DSButtonStyle.dsPrimary.isIconOnly)
  }

  @Test(arguments: [
    TintCase(tint: .success, role: nil, expected: .success),
    TintCase(tint: .success, role: .destructive, expected: .success),
    TintCase(tint: nil, role: .destructive, expected: .error),
    TintCase(tint: nil, role: .cancel, expected: .accent),
    TintCase(tint: nil, role: nil, expected: .accent)
  ])
  func `the caller's tint wins over the destructive role`(scenario: TintCase) {
    let explicit = scenario.tint.flatMap { DSTint(DSColorFamilyShapeStyle(family: $0, member: .base)) }

    let resolved = DSTint.resolved(explicit, role: scenario.role, kind: .prominent, in: DSColorTheme(accent: .orange))
    #expect(resolved?.family == scenario.expected)
  }

  @Test(arguments: [DSButtonKind.prominent, .glassProminent])
  func `the primary button takes the default accent, except on apple tv`(kind: DSButtonKind) {
    let resolved = DSTint.resolved(nil, role: nil, kind: kind, in: .default)
    #if os(tvOS)
    #expect(resolved == nil)
    #expect(DSTint.resolved(DSTint(.dsAccent), role: nil, kind: kind, in: .default) == nil)
    #else
    #expect(resolved?.family == .accent)
    #endif
  }

  @Test func `only a tint the caller passes counts as explicit`() {
    #expect(DSButtonStyle.dsPrimary.tint == nil)
    #expect(DSButtonStyle.dsIcon(hierarchy: .primary).tint == nil)
    #expect(DSButtonStyle.dsPrimary(tint: .red).tint != nil)
    #expect(DSButtonStyle.dsPrimary(tint: .dsSuccess).tint != nil)
    #expect(DSButtonStyle.dsIcon(tint: .secondary).tint != nil)
  }

  @Test func `only a plain icon button keeps a minimum size`() {
    #expect(DSButtonStyle.dsIcon.keepsMinimumSize)
    #expect(!DSButtonStyle.dsIcon(hierarchy: .secondary).keepsMinimumSize)
    #expect(!DSButtonStyle.dsIcon(hierarchy: .primary).keepsMinimumSize)
    #expect(!DSButtonStyle.dsTertiary.keepsMinimumSize)
  }
}
