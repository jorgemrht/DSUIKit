import DSUIKit
import SwiftUI

struct ColorStaticSample: Identifiable {
  let name: String
  let color: Color

  var id: String {
    name
  }

  static let all = [
    Self(name: "Color.dsGroupedBackground", color: .dsGroupedBackground),
    Self(name: "Color.dsGroupedBackgroundSecondary", color: .dsGroupedBackgroundSecondary),
    Self(name: "Color.dsSeparatorOpaque", color: .dsSeparatorOpaque),
    Self(name: "Color.dsAccent", color: .dsAccent),
    Self(name: "Color.dsAccentBackground", color: .dsAccentBackground),
    Self(name: "Color.dsAccentLabel", color: .dsAccentLabel),
    Self(name: "Color.dsAccentProminentLabel", color: .dsAccentProminentLabel),
    Self(name: "Color.dsSecondaryAccent", color: .dsSecondaryAccent),
    Self(name: "Color.dsSecondaryAccentBackground", color: .dsSecondaryAccentBackground),
    Self(name: "Color.dsSecondaryAccentLabel", color: .dsSecondaryAccentLabel),
    Self(name: "Color.dsSecondaryAccentProminentLabel", color: .dsSecondaryAccentProminentLabel),
    Self(name: "Color.dsTertiaryAccent", color: .dsTertiaryAccent),
    Self(name: "Color.dsTertiaryAccentBackground", color: .dsTertiaryAccentBackground),
    Self(name: "Color.dsTertiaryAccentLabel", color: .dsTertiaryAccentLabel),
    Self(name: "Color.dsTertiaryAccentProminentLabel", color: .dsTertiaryAccentProminentLabel),
    Self(name: "Color.dsError", color: .dsError),
    Self(name: "Color.dsErrorBackground", color: .dsErrorBackground),
    Self(name: "Color.dsErrorLabel", color: .dsErrorLabel),
    Self(name: "Color.dsErrorProminentLabel", color: .dsErrorProminentLabel),
    Self(name: "Color.dsSuccess", color: .dsSuccess),
    Self(name: "Color.dsSuccessBackground", color: .dsSuccessBackground),
    Self(name: "Color.dsSuccessLabel", color: .dsSuccessLabel),
    Self(name: "Color.dsSuccessProminentLabel", color: .dsSuccessProminentLabel),
    Self(name: "Color.dsWarning", color: .dsWarning),
    Self(name: "Color.dsWarningBackground", color: .dsWarningBackground),
    Self(name: "Color.dsWarningLabel", color: .dsWarningLabel),
    Self(name: "Color.dsWarningProminentLabel", color: .dsWarningProminentLabel),
    Self(name: "Color.dsInfo", color: .dsInfo),
    Self(name: "Color.dsInfoBackground", color: .dsInfoBackground),
    Self(name: "Color.dsInfoLabel", color: .dsInfoLabel),
    Self(name: "Color.dsInfoProminentLabel", color: .dsInfoProminentLabel),
    Self(name: "Color.dsInverseBackground", color: .dsInverseBackground),
    Self(name: "Color.dsInverseLabel", color: .dsInverseLabel),
    Self(name: "Color.dsInverseAccent", color: .dsInverseAccent),
    Self(name: "Color.dsDimming", color: .dsDimming),
    Self(name: "Color.dsShadow", color: .dsShadow)
  ]
}
