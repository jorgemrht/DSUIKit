import SwiftUI

public enum DSStatus: Sendable, CaseIterable {
  case success
  case warning
  case error
  case info
}

extension DSStatus {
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
