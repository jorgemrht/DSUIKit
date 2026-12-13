import SwiftUI

struct DSColorFamilyColors {
  let base: Color
  let background: Color?
  let label: Color?
  let prominentLabel: Color?

  init(
    base: Color,
    background: Color? = nil,
    label: Color? = nil,
    prominentLabel: Color? = nil
  ) {
    self.base = base
    self.background = background
    self.label = label
    self.prominentLabel = prominentLabel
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
