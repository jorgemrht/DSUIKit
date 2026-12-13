import SwiftUI

public enum DSBannerStyle: Sendable, CaseIterable {
  case success
  case warning
  case error
  case info
}

public extension View {
  func dsBannerStyle(_ style: DSBannerStyle) -> some View {
    modifier(DSBannerStyleModifier(style: style))
  }
}

private struct DSBannerStyleModifier: ViewModifier {
  let style: DSBannerStyle

  func body(content: Content) -> some View {
    content
      .dsKeepsClearOfFold()
      .font(.body.weight(.semibold))
      .foregroundStyle(style.foreground)
      .background(style.background, ignoresSafeAreaEdges: [.bottom, .horizontal])
      .background(.dsBackground, ignoresSafeAreaEdges: [.bottom, .horizontal])
  }
}

extension DSBannerStyle {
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
