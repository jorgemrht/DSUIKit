#if os(iOS)
@testable import DSUIKit
import SwiftUI
import Testing
import UIKit

struct GroupedBackgroundTests {
  @Test(arguments: ColorScheme.allCases, ColorSchemeContrast.allCases)
  func `the default grouped backgrounds are apple's`(scheme: ColorScheme, contrast: ColorSchemeContrast) {
    let levels: [(Color, UIColor)] = [
      (.dsGroupedBackground, .systemGroupedBackground),
      (.dsGroupedBackgroundSecondary, .secondarySystemGroupedBackground),
      (.dsGroupedBackgroundTertiary, .tertiarySystemGroupedBackground)
    ]
    for (color, apple) in levels {
      #expect(isClose(
        rgba(color, scheme: scheme, contrast: contrast),
        rgba(Color(apple), scheme: scheme, contrast: contrast)
      ))
    }
  }

  @MainActor
  @Test(arguments: [DSCardVariant.shadow, .bordered])
  func `a card stands out in a dark sheet as apple's group box does`(variant: DSCardVariant) async throws {
    let sheet = UITraitCollection { traits in
      traits.userInterfaceStyle = .dark
      traits.userInterfaceLevel = .elevated
    }
    let card = try await color(of: Color.clear.frame(width: 100, height: 100).dsCard(variant))
    let groupBox = try await color(of: GroupBox { Color.clear.frame(width: 100, height: 100) })
    let background = UIColor.systemGroupedBackground.resolvedColor(with: sheet)

    #expect(card == groupBox)
    #expect(try await card != color(of: Color(background).frame(width: 100, height: 100)))
  }

  @MainActor
  private func color(of content: some View) async throws -> [Int] {
    let window = HostWindow(content)
    window.elevateInDark()
    try await window.settle()
    let image = try #require(window.pixels.flatMap(UIImage.init(data:)))
    return try Rendering(Image(uiImage: image).resizable(), width: 300, height: 300).color(x: 0.5, y: 0.5)
  }

  private func rgba(_ color: Color, scheme: ColorScheme, contrast: ColorSchemeContrast) -> [Float] {
    var environment = EnvironmentValues()
    environment.colorScheme = scheme
    environment._colorSchemeContrast = contrast
    let resolved = color.resolve(in: environment)
    return [resolved.red, resolved.green, resolved.blue, resolved.opacity]
  }
}
#endif
