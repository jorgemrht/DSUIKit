import SwiftUI

enum DSColorFamily: Hashable, CaseIterable {
  case accent
  case secondaryAccent
  case tertiaryAccent
  case error
  case success
  case warning
  case info

  enum Member: Hashable, CaseIterable {
    case base
    case background
    case label
    case prominentLabel
  }
}
