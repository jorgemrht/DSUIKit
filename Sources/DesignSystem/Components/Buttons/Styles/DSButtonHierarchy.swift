public enum DSButtonHierarchy: Sendable, CaseIterable {
  case primary
  case secondary
  case tertiary

  var kind: DSButtonKind {
    switch self {
    case .primary: .prominent
    case .secondary: .bordered
    case .tertiary: .borderless
    }
  }

  var glassKind: DSButtonKind {
    switch self {
    case .primary: .glassProminent
    case .secondary, .tertiary: .glass
    }
  }
}
