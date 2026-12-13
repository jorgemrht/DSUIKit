import dsUIkit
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
  static let freeCount = all.flatMap(\.roles).filter(\.isFree).count

  static let all: [Self] = [
    Self(title: .colorsGroupLabel, roles: [
      ColorRoleSample(".dsLabel", .dsLabel, custom: .set),
      ColorRoleSample(".dsLabel.secondary", .dsLabel.secondary, custom: .set),
      ColorRoleSample(".dsLabel.tertiary", .dsLabel.tertiary),
      ColorRoleSample(".dsLabel.quaternary", .dsLabel.quaternary, free: true),
      ColorRoleSample(".dsPlaceholder", .dsPlaceholder),
      ColorRoleSample(".dsLink", .dsLink, free: true, custom: .set)
    ]),
    Self(title: .colorsGroupBackground, roles: [
      ColorRoleSample(".dsBackground", .dsBackground, custom: .set),
      ColorRoleSample(".dsBackground.secondary", .dsBackground.secondary, custom: .set),
      ColorRoleSample(".dsBackground.tertiary", .dsBackground.tertiary, free: true)
    ]),
    Self(title: .colorsGroupGroupedBackground, roles: [
      ColorRoleSample(".dsGroupedBackground", .dsGroupedBackground, library: true, custom: .set),
      ColorRoleSample(".dsGroupedBackground.secondary", .dsGroupedBackground.secondary, library: true, custom: .set)
    ]),
    Self(title: .colorsGroupFill, roles: [
      ColorRoleSample(".dsFill", .dsFill),
      ColorRoleSample(".dsFill.secondary", .dsFill.secondary, free: true),
      ColorRoleSample(".dsFill.tertiary", .dsFill.tertiary, custom: .set),
      ColorRoleSample(".dsFill.quaternary", .dsFill.quaternary),
      ColorRoleSample(".dsFill.quinary", .dsFill.quinary, free: true)
    ]),
    Self(title: .colorsGroupSeparator, roles: [
      ColorRoleSample(".dsSeparator", .dsSeparator, custom: .set),
      ColorRoleSample(".dsSeparator.opaque", .dsSeparator.opaque, library: true, custom: .set)
    ]),
    Self(title: .colorsGroupAccent, roles: [
      ColorRoleSample(".dsAccent", .dsAccent, custom: .set),
      ColorRoleSample(".dsAccent.background", .dsAccent.background, custom: .set),
      ColorRoleSample(".dsAccent.label", .dsAccent.label, custom: .set),
      ColorRoleSample(".dsAccent.prominentLabel", .dsAccent.prominentLabel)
    ]),
    Self(title: .colorsGroupSecondaryAccent, roles: [
      ColorRoleSample(".dsSecondaryAccent", .dsSecondaryAccent, custom: .set),
      ColorRoleSample(".dsSecondaryAccent.background", .dsSecondaryAccent.background, custom: .derived),
      ColorRoleSample(".dsSecondaryAccent.label", .dsSecondaryAccent.label),
      ColorRoleSample(".dsSecondaryAccent.prominentLabel", .dsSecondaryAccent.prominentLabel)
    ]),
    Self(title: .colorsGroupTertiaryAccent, roles: [
      ColorRoleSample(".dsTertiaryAccent", .dsTertiaryAccent, custom: .set),
      ColorRoleSample(".dsTertiaryAccent.background", .dsTertiaryAccent.background, custom: .derived),
      ColorRoleSample(".dsTertiaryAccent.label", .dsTertiaryAccent.label),
      ColorRoleSample(".dsTertiaryAccent.prominentLabel", .dsTertiaryAccent.prominentLabel, custom: .set)
    ]),
    Self(title: .colorsGroupError, roles: [
      ColorRoleSample(".dsError", .dsError, custom: .set),
      ColorRoleSample(".dsError.background", .dsError.background, custom: .derived),
      ColorRoleSample(".dsError.label", .dsError.label),
      ColorRoleSample(".dsError.prominentLabel", .dsError.prominentLabel, custom: .set)
    ]),
    Self(title: .colorsGroupSuccess, roles: [
      ColorRoleSample(".dsSuccess", .dsSuccess),
      ColorRoleSample(".dsSuccess.background", .dsSuccess.background),
      ColorRoleSample(".dsSuccess.label", .dsSuccess.label),
      ColorRoleSample(".dsSuccess.prominentLabel", .dsSuccess.prominentLabel, free: true)
    ]),
    Self(title: .colorsGroupWarning, roles: [
      ColorRoleSample(".dsWarning", .dsWarning),
      ColorRoleSample(".dsWarning.background", .dsWarning.background),
      ColorRoleSample(".dsWarning.label", .dsWarning.label),
      ColorRoleSample(".dsWarning.prominentLabel", .dsWarning.prominentLabel, free: true)
    ]),
    Self(title: .colorsGroupInfo, roles: [
      ColorRoleSample(".dsInfo", .dsInfo),
      ColorRoleSample(".dsInfo.background", .dsInfo.background),
      ColorRoleSample(".dsInfo.label", .dsInfo.label),
      ColorRoleSample(".dsInfo.prominentLabel", .dsInfo.prominentLabel, free: true)
    ]),
    Self(title: .colorsGroupInverse, roles: [
      ColorRoleSample(".dsInverseBackground", .dsInverseBackground, library: true, free: true),
      ColorRoleSample(".dsInverseLabel", .dsInverseLabel, library: true, free: true),
      ColorRoleSample(".dsInverseAccent", .dsInverseAccent, library: true, free: true)
    ]),
    Self(title: .colorsGroupLayers, roles: [
      ColorRoleSample(".dsDimming", .dsDimming, library: true),
      ColorRoleSample(".dsShadow", .dsShadow)
    ])
  ]
}
