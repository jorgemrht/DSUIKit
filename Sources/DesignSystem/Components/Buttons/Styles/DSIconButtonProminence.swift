import SwiftUI

public enum DSIconButtonProminence: Sendable, CaseIterable {
  case plain
  case secondary
  case primary

  var kind: DSButtonKind {
    switch self {
    case .plain: .borderless
    case .secondary: .bordered
    case .primary: .prominent
    }
  }

  var glassKind: DSButtonKind {
    switch self {
    case .plain, .secondary: .glass
    case .primary: .glassProminent
    }
  }
}
