import SwiftUI

public enum DSIconButtonProminence: Sendable, CaseIterable {
  case plain
  case secondary
  case primary

  func appearance(isDestructive: Bool) -> DSButtonAppearance {
    switch (self, isDestructive) {
    case (.plain, false): .plain
    case (.secondary, false): .secondary
    case (.primary, false): .primary
    case (.plain, true): .destructivePlain
    case (.secondary, true): .destructiveSecondary
    case (.primary, true): .destructivePrimary
    }
  }

  func glassAppearance(isDestructive: Bool) -> DSButtonAppearance {
    switch (self, isDestructive) {
    case (.plain, false): .glassPlain
    case (.secondary, false): .glassTinted
    case (.primary, false): .glassPrimary
    case (.plain, true), (.secondary, true): .destructivePlain
    case (.primary, true): .glassDestructivePrimary
    }
  }
}
