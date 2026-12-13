import SwiftUI

public enum DSIconButtonProminence: Sendable, CaseIterable {
  case plain
  case bordered
  case primary

  func appearance(isDestructive: Bool) -> DSButtonAppearance {
    switch (self, isDestructive) {
    case (.plain, false): .plain
    case (.bordered, false): .secondary
    case (.primary, false): .primary
    case (.plain, true): .destructivePlain
    case (.bordered, true): .destructiveSecondary
    case (.primary, true): .destructivePrimary
    }
  }

  func glassAppearance(isDestructive: Bool) -> DSButtonAppearance {
    switch (self, isDestructive) {
    case (.plain, false): .glassPlain
    case (.bordered, false): .glassBordered
    case (.primary, false): .glassPrimary
    case (.plain, true), (.bordered, true): .destructivePlain
    case (.primary, true): .glassDestructivePrimary
    }
  }
}
