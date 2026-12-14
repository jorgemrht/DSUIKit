import dsUIkit
import SwiftUI
import Testing

struct TokenTests {
  @Test func `spacing tokens follow the documented scale`() {
    let spacing: [CGFloat] = [
      .spacingXXXXS, .spacingXXXS, .spacingXXS, .spacingXS, .spacingS,
      .spacingM, .spacingL, .spacingXL, .spacingXXL
    ]
    #expect(spacing == [2, 4, 8, 12, 16, 24, 32, 40, 48])
  }

  @Test func `corner radius tokens grow monotonically from zero`() {
    let radii: [CGFloat] = [
      .cornerRadiusNone, .cornerRadiusXS, .cornerRadiusS, .cornerRadiusM,
      .cornerRadiusL, .cornerRadiusXL, .cornerRadiusXXL
    ]
    #expect(radii == [0, 4, 8, 12, 16, 24, 32])
    #expect(radii == radii.sorted())
  }

  @Test func `control sizes start at the platform default control size`() {
    let controls: [CGFloat] = [.controlSizeS, .controlSizeM, .controlSizeL, .controlSizeXL]
    #if os(macOS)
    #expect(controls == [28, 32, 40, 52])
    #elseif os(tvOS)
    #expect(controls == [66, 70, 78, 90])
    #elseif os(visionOS)
    #expect(controls == [60, 64, 72, 84])
    #else
    #expect(controls == [44, 48, 56, 68])
    #endif
  }

  @Test func `the large icon is bigger than the medium one`() {
    #expect(CGFloat.iconSizeM < .iconSizeL)
  }

  @Test(arguments: [
    (Double.opacityDisabled, 0.38),
    (Double.opacityDisabledSubtle, 0.12),
    (Double.opacityDisabledOutline, 0.24),
    (Double.opacityDisabledFill, 0.04),
    (Double.opacityPressedContent, 0.70),
    (Double.opacityPressedOverlay, 0.10),
    (Double.opacityPressedFill, 0.08),
    (Double.opacityDisabledControl, 0.5)
  ])
  func `opacity tokens keep their state values`(token: Double, expected: Double) {
    #expect(token == expected)
  }
}
