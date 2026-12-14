@testable import dsUIkit
import SwiftUI
import Testing

struct ButtonStyleTests {
  @Test(arguments: [
    (DSIconButtonProminence.plain, DSButtonKind.borderless, DSButtonKind.glass),
    (.secondary, .bordered, .glass),
    (.primary, .prominent, .glassProminent)
  ])
  func `icon prominence picks Apple's button style`(
    prominence: DSIconButtonProminence,
    kind: DSButtonKind,
    glassKind: DSButtonKind
  ) {
    #expect(prominence.kind == kind)
    #expect(prominence.glassKind == glassKind)
  }

  @Test func `text button styles use Apple's styles`() {
    #expect(DSButtonStyle.dsPrimary.kind == .prominent)
    #expect(DSButtonStyle.dsSecondary.kind == .bordered)
    #expect(DSButtonStyle.dsTertiary.kind == .borderless)
    #expect(DSButtonStyle.dsGlass.kind == .glass)
    #expect(DSButtonStyle.dsGlassProminent.kind == .glassProminent)
  }

  @Test func `icon and fab styles draw only the icon`() {
    #expect(DSButtonStyle.dsIcon.isIconOnly)
    #expect(DSButtonStyle.dsGlassIcon.isIconOnly)
    #expect(DSButtonStyle.dsFAB.isIconOnly)
    #expect(DSButtonStyle.dsGlassFAB.isIconOnly)
    #expect(!DSButtonStyle.dsPrimary.isIconOnly)
  }

  @Test(arguments: [
    (DSFABVariant.primaryContainer, "dsAccent"),
    (.secondaryContainer, "dsSecondaryAccent"),
    (.tertiaryContainer, "dsTertiaryAccent")
  ])
  func `fab variants tint with their accent`(variant: DSFABVariant, tint: String) {
    #expect(described(DSAppearanceColor(variant.tint)) == tint)
  }
}
