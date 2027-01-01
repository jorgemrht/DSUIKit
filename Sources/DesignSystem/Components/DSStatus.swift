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

extension DSStatus {
  var systemSymbol: DSSystemSymbol {
    switch self {
    case .success: DSSystemSymbol("checkmark.circle")
    case .warning: DSSystemSymbol("exclamationmark.triangle")
    case .error: DSSystemSymbol("exclamationmark.octagon")
    case .info: DSSystemSymbol("info.circle")
    }
  }
}
