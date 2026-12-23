import DSUIKit
import Foundation
import SwiftUI

struct ColorRoleGroup: Identifiable {
  let title: LocalizedStringResource
  let roles: [ColorRoleSample]

  var id: String {
    title.key
  }

  static let roleCount = all.map(\.roles.count).reduce(0, +)
  static let libraryCount = all.flatMap(\.roles).filter(\.isLibraryDefault).count
  static let unusedCount = all.flatMap(\.roles).filter(\.isUnusedByComponents).count

  static let all: [Self] = [
    Self(title: .colorsGroupLabel, roles: [
      ColorRoleSample(".dsLabel", .dsLabel),
      ColorRoleSample(".dsLabel.secondary", .dsLabel.secondary),
      ColorRoleSample(".dsLabel.tertiary", .dsLabel.tertiary),
      ColorRoleSample(".dsLabel.quaternary", .dsLabel.quaternary, unused: true),
      ColorRoleSample(".dsLabel.quinary", .dsLabel.quinary, unused: true),
      ColorRoleSample(".dsPlaceholder", .dsPlaceholder),
      ColorRoleSample(".dsLink", .dsLink, unused: true)
    ]),
    Self(title: .colorsGroupBackground, roles: [
      ColorRoleSample(".dsBackground", .dsBackground),
      ColorRoleSample(".dsBackground.secondary", .dsBackground.secondary),
      ColorRoleSample(".dsBackground.tertiary", .dsBackground.tertiary, unused: true)
    ]),
    Self(title: .colorsGroupGroupedBackground, roles: [
      ColorRoleSample(".dsGroupedBackground", .dsGroupedBackground, library: true),
      ColorRoleSample(".dsGroupedBackground.secondary", .dsGroupedBackground.secondary, library: true),
      ColorRoleSample(".dsGroupedBackground.tertiary", .dsGroupedBackground.tertiary, library: true, unused: true)
    ]),
    Self(title: .colorsGroupFill, roles: [
      ColorRoleSample(".dsFill", .dsFill, unused: true),
      ColorRoleSample(".dsFill.secondary", .dsFill.secondary, unused: true),
      ColorRoleSample(".dsFill.tertiary", .dsFill.tertiary, unused: true),
      ColorRoleSample(".dsFill.quaternary", .dsFill.quaternary, unused: true),
      ColorRoleSample(".dsFill.quinary", .dsFill.quinary, unused: true)
    ]),
    Self(title: .colorsGroupSeparator, roles: [
      ColorRoleSample(".dsSeparator", .dsSeparator),
      ColorRoleSample(".dsSeparator.opaque", .dsSeparator.opaque, library: true, unused: true)
    ]),
    Self(title: .colorsGroupAccent, roles: [
      ColorRoleSample(".dsAccent", .dsAccent),
      ColorRoleSample(".dsAccent.background", .dsAccent.background, unused: true),
      ColorRoleSample(".dsAccent.label", .dsAccent.label, unused: true),
      ColorRoleSample(".dsAccent.prominentLabel", .dsAccent.prominentLabel, library: true)
    ]),
    Self(title: .colorsGroupError, roles: [
      ColorRoleSample(".dsError", .dsError),
      ColorRoleSample(".dsError.background", .dsError.background),
      ColorRoleSample(".dsError.label", .dsError.label),
      ColorRoleSample(".dsError.prominentLabel", .dsError.prominentLabel, library: true)
    ]),
    Self(title: .colorsGroupSuccess, roles: [
      ColorRoleSample(".dsSuccess", .dsSuccess),
      ColorRoleSample(".dsSuccess.background", .dsSuccess.background),
      ColorRoleSample(".dsSuccess.label", .dsSuccess.label),
      ColorRoleSample(".dsSuccess.prominentLabel", .dsSuccess.prominentLabel, library: true)
    ]),
    Self(title: .colorsGroupWarning, roles: [
      ColorRoleSample(".dsWarning", .dsWarning),
      ColorRoleSample(".dsWarning.background", .dsWarning.background),
      ColorRoleSample(".dsWarning.label", .dsWarning.label),
      ColorRoleSample(".dsWarning.prominentLabel", .dsWarning.prominentLabel, library: true)
    ]),
    Self(title: .colorsGroupInfo, roles: [
      ColorRoleSample(".dsInfo", .dsInfo),
      ColorRoleSample(".dsInfo.background", .dsInfo.background),
      ColorRoleSample(".dsInfo.label", .dsInfo.label),
      ColorRoleSample(".dsInfo.prominentLabel", .dsInfo.prominentLabel, library: true)
    ]),
    Self(title: .colorsGroupLayers, roles: [
      ColorRoleSample(".dsDimming", .dsDimming, library: true),
      ColorRoleSample(".dsShadow", .dsShadow)
    ])
  ]
}
