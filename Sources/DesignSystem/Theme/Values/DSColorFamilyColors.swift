import SwiftUI

struct DSColorFamilyColors {
  let customBase: Color?
  let defaultBase: Color
  let background: Color?
  let label: Color?
  let prominentLabel: Color?

  init(
    customBase: Color? = nil,
    defaultBase: Color,
    background: Color? = nil,
    label: Color? = nil,
    prominentLabel: Color? = nil
  ) {
    self.customBase = customBase
    self.defaultBase = defaultBase
    self.background = background
    self.label = label
    self.prominentLabel = prominentLabel
  }

  var base: Color {
    customBase ?? defaultBase
  }

  func color(for member: DSColorFamily.Member) -> Color {
    switch member {
    case .base: base
    case .background: background ?? Color(DSSoftBackgroundStyle(base: base))
    case .label: label ?? .primary
    case .prominentLabel: prominentLabel ?? DSLibraryColor.prominentLabel
    }
  }
}
