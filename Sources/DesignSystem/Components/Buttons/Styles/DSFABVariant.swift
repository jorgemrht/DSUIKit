import SwiftUI

public enum DSFABVariant: Sendable, CaseIterable {
  case primaryContainer
  case secondaryContainer
  case tertiaryContainer

  var tint: DSColorFamilyShapeStyle {
    switch self {
    case .primaryContainer: .dsAccent
    case .secondaryContainer: .dsSecondaryAccent
    case .tertiaryContainer: .dsTertiaryAccent
    }
  }
}
