@testable import DSUIKit
import SwiftUI
import Testing

struct ProminenceCase: Sendable {
  let role: DSColorRole
  let prominence: BackgroundProminence
  let yields: Bool
}

struct ProminentLabelCase: Sendable {
  let family: DSColorFamily?
  let kind: DSButtonKind
  let drawsTheLabel: Bool
}

struct MarkCase: Sendable {
  let red: Float
  let green: Float
  let blue: Float
  let prefersBlack: Bool
}

struct ThemeRulesTests {
  #if os(visionOS)
  private static let borderedDrawsTheLabel = true
  #else
  private static let borderedDrawsTheLabel = false
  #endif

  @Test(arguments: [
    ProminenceCase(role: .label, prominence: .increased, yields: true),
    ProminenceCase(role: .labelQuaternary, prominence: .increased, yields: true),
    ProminenceCase(role: .labelQuinary, prominence: .increased, yields: true),
    ProminenceCase(role: .label, prominence: .standard, yields: false),
    ProminenceCase(role: .background, prominence: .increased, yields: false),
    ProminenceCase(role: .family(.error, .label), prominence: .increased, yields: false)
  ])
  func `only the label roles yield to a selected background`(scenario: ProminenceCase) {
    #expect(scenario.role.yieldsToSelection(in: scenario.prominence) == scenario.yields)
  }

  @Test(arguments: [
    ProminentLabelCase(family: .error, kind: .prominent, drawsTheLabel: true),
    ProminentLabelCase(family: .error, kind: .glassProminent, drawsTheLabel: true),
    ProminentLabelCase(family: .error, kind: .bordered, drawsTheLabel: borderedDrawsTheLabel),
    ProminentLabelCase(family: .error, kind: .borderless, drawsTheLabel: false),
    ProminentLabelCase(family: .accent, kind: .prominent, drawsTheLabel: false),
    ProminentLabelCase(family: nil, kind: .prominent, drawsTheLabel: false)
  ])
  func `a prominent button draws the label the theme sets for its family`(scenario: ProminentLabelCase) {
    let theme = DSColorTheme(errorProminentLabel: .black)

    #expect((theme.prominentLabel(on: scenario.family, scenario.kind) != nil) == scenario.drawsTheLabel)
  }

  @Test func `only a theme that sets the accent carries a tint`() {
    #expect(DSColorTheme.default.accentColors.customBase == nil)
    #expect(DSColorTheme(error: .pink).accentColors.customBase == nil)
    #expect(DSColorTheme(accent: .pink).accentColors.customBase == .pink)
  }

  @Test func `a checkbox takes the family of a role it is tinted with`() {
    #expect(DSOnTintShapeStyle(tint: .dsSuccess).family == .success)
    #expect(DSOnTintShapeStyle(tint: .dsSuccess.background).family == nil)
    #expect(DSOnTintShapeStyle(tint: Color.pink).family == nil)
    #expect(DSOnTintShapeStyle(tint: Color.pink).color == .pink)
    #expect(DSOnTintShapeStyle(tint: .dsSuccess.background).color != nil)
  }

  @Test(arguments: [
    MarkCase(red: 1, green: 1, blue: 1, prefersBlack: true),
    MarkCase(red: 0, green: 0, blue: 0, prefersBlack: false),
    MarkCase(red: 1, green: 0.8, blue: 0, prefersBlack: true),
    MarkCase(red: 0, green: 0, blue: 0.55, prefersBlack: false)
  ])
  func `a mark on any color takes black or white by contrast`(scenario: MarkCase) {
    let background = Color.Resolved(red: scenario.red, green: scenario.green, blue: scenario.blue)

    #expect(DSOnTintShapeStyle.prefersBlack(on: background) == scenario.prefersBlack)
  }
}
