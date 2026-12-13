import SwiftUI

enum DSColorRole: Hashable {
  case label
  case labelSecondary
  case labelTertiary
  case labelQuaternary
  case placeholder
  case link
  case background
  case backgroundSecondary
  case backgroundTertiary
  case groupedBackground
  case groupedBackgroundSecondary
  case fill
  case fillSecondary
  case fillTertiary
  case fillQuaternary
  case fillQuinary
  case separator
  case separatorOpaque
  case family(DSColorFamily, DSColorFamily.Member)
  case inverseBackground
  case inverseLabel
  case inverseAccent
  case dimming
  case shadow
}

extension DSColorRole: CaseIterable {
  static let allCases: [Self] = [
    .label,
    .labelSecondary,
    .labelTertiary,
    .labelQuaternary,
    .placeholder,
    .link,
    .background,
    .backgroundSecondary,
    .backgroundTertiary,
    .groupedBackground,
    .groupedBackgroundSecondary,
    .fill,
    .fillSecondary,
    .fillTertiary,
    .fillQuaternary,
    .fillQuinary,
    .separator,
    .separatorOpaque,
    .inverseBackground,
    .inverseLabel,
    .inverseAccent,
    .dimming,
    .shadow
  ] + DSColorFamily.allCases.flatMap { family in
    DSColorFamily.Member.allCases.map { member in .family(family, member) }
  }
}

extension DSColorRole {
  var storesColor: Bool {
    switch self {
    case .label, .labelSecondary, .labelTertiary, .labelQuaternary, .placeholder, .link,
         .background, .backgroundSecondary, .backgroundTertiary,
         .fill, .fillSecondary, .fillTertiary, .fillQuaternary, .fillQuinary, .separator:
      false
    case .groupedBackground, .groupedBackgroundSecondary, .separatorOpaque, .family,
         .inverseBackground, .inverseLabel, .inverseAccent, .dimming, .shadow:
      true
    }
  }
}
