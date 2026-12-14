import SwiftUI

public enum DSBannerVariant: Sendable, CaseIterable {
  case success
  case warning
  case error
  case info
}

public extension View {
  func dsBanner(_ variant: DSBannerVariant) -> some View {
    modifier(DSBannerModifier(variant: variant))
  }
}

private struct DSBannerModifier: ViewModifier {
  let variant: DSBannerVariant

  func body(content: Content) -> some View {
    content
      .dsKeepsClearOfFold()
      .font(.body.weight(.semibold))
      .foregroundStyle(variant.foreground)
      .background(variant.background, ignoresSafeAreaEdges: [.bottom, .horizontal])
      .background(.dsBackground, ignoresSafeAreaEdges: [.bottom, .horizontal])
  }
}

extension DSBannerVariant {
  var symbol: DSColorFamilyShapeStyle {
    switch self {
    case .success: .dsSuccess
    case .warning: .dsWarning
    case .error: .dsError
    case .info: .dsInfo
    }
  }

  var foreground: DSColorFamilyShapeStyle {
    symbol.label
  }

  var background: DSColorFamilyShapeStyle {
    symbol.background
  }
}
