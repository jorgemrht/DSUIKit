@testable import dsUIkit
import SwiftUI
import Testing

struct FormStyleTests {
  @Test(arguments: [
    (Prominence.standard, Font.body.weight(.semibold), "dsLabel.secondary"),
    (.increased, Font.title3.weight(.semibold), "dsLabel")
  ])
  func `the section header follows the header prominence`(prominence: Prominence, font: Font, color: String) {
    #expect(DSFormStyle.headerFont(prominence) == font)
    #expect(described(DSAppearanceColor(DSFormStyle.headerColor(prominence))) == color)
  }

  @Test(arguments: [
    (true, "dsLabel", "dsLabel.secondary"),
    (false, "dsLabel.tertiary", "dsLabel.tertiary")
  ])
  func `an unavailable row draws its label and value in the tertiary label`(
    isEnabled: Bool,
    label: String,
    value: String
  ) {
    #expect(described(DSAppearanceColor(DSFormRowColors.label(isEnabled: isEnabled))) == label)
    #expect(described(DSAppearanceColor(DSFormRowColors.value(isEnabled: isEnabled))) == value)
  }
}
