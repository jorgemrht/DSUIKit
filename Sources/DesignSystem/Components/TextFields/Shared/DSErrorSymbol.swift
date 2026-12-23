import SwiftUI

struct DSErrorSymbol: ViewModifier {
  let isShown: Bool
  let color: DSAppearanceColor

  @Environment(\.isEnabled) private var isEnabled

  func body(content: Content) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: .spacingXXXS) {
      if isShown, isEnabled {
        Image(systemSymbol: .fieldError)
          .symbolRenderingMode(.palette)
          .foregroundStyle(DSOnTintShapeStyle(tint: color), color)
          .accessibilityHidden(true)
      }
      content
    }
  }
}

private extension DSSystemSymbol {
  static let fieldError = Self("exclamationmark.circle.fill")
}
