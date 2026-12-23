@testable import DSUIKit
import SwiftUI
import Testing

#if !os(watchOS)
@MainActor
struct ProminentLabelContrastTests {
  nonisolated private static let kinds = [DSButtonKind.prominent, .glassProminent]

  @Test(arguments: kinds)
  func `the label turns black over a light tint that needs contrast`(kind: DSButtonKind) throws {
    let label = try #require(label(on: .yellow, kind: kind, needsContrast: true))
    #expect(label.resolve(in: EnvironmentValues()) == Color.black.resolve(in: EnvironmentValues()))
  }

  @Test(arguments: kinds)
  func `the label stays white over a dark tint that needs contrast`(kind: DSButtonKind) throws {
    let label = try #require(label(on: Color(red: 0, green: 0, blue: 0.5), kind: kind, needsContrast: true))
    #expect(label.resolve(in: EnvironmentValues()) == Color.white.resolve(in: EnvironmentValues()))
  }

  @Test func `the label the theme sets wins over the contrasting one`() {
    let colors = DSColorTheme(accentProminentLabel: .mint)
    #expect(DSTint.label(
      of: DSTint(.dsAccent),
      role: nil,
      kind: .prominent,
      in: colors,
      needsContrast: true
    ) == .mint)
  }

  #if !os(visionOS)
  @Test func `the label is apple's when it needs no more contrast`() {
    #expect(label(on: .yellow, kind: .prominent, needsContrast: false) == nil)
  }

  @Test(arguments: [DSButtonKind.bordered, .borderless, .glass])
  func `a button without a solid fill keeps its label`(kind: DSButtonKind) {
    #expect(label(on: .yellow, kind: kind, needsContrast: true) == nil)
  }
  #endif

  @Test func `only dark mode with increase contrast needs more contrast`() {
    var environment = EnvironmentValues()
    environment.colorScheme = .dark
    #expect(!environment.prominentLabelNeedsContrast)
    environment._colorSchemeContrast = .increased
    #expect(environment.prominentLabelNeedsContrast)
    environment.colorScheme = .light
    #expect(!environment.prominentLabelNeedsContrast)
  }

  private func label(on tint: Color, kind: DSButtonKind, needsContrast: Bool) -> Color? {
    DSTint.label(of: DSTint(tint), role: nil, kind: kind, in: .default, needsContrast: needsContrast)
  }
}
#endif
