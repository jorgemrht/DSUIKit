import SwiftUI

public struct DSColorFamilyShapeStyle: ShapeStyle, DSRoleShapeStyle, Hashable {
  let family: DSColorFamily
  let member: DSColorFamily.Member

  var role: DSColorRole {
    .family(family, member)
  }

  public func resolve(in environment: EnvironmentValues) -> Color.Resolved {
    DSThemeColorShapeStyle(role: role).resolve(in: environment)
  }

  public var background: Self {
    Self(family: family, member: .background)
  }

  public var label: Self {
    Self(family: family, member: .label)
  }

  public var prominentLabel: Self {
    Self(family: family, member: .prominentLabel)
  }
}

public extension ShapeStyle where Self == DSColorFamilyShapeStyle {
  static var dsAccent: Self {
    Self(family: .accent, member: .base)
  }

  static var dsSecondaryAccent: Self {
    Self(family: .secondaryAccent, member: .base)
  }

  static var dsTertiaryAccent: Self {
    Self(family: .tertiaryAccent, member: .base)
  }

  static var dsError: Self {
    Self(family: .error, member: .base)
  }

  static var dsSuccess: Self {
    Self(family: .success, member: .base)
  }

  static var dsWarning: Self {
    Self(family: .warning, member: .base)
  }

  static var dsInfo: Self {
    Self(family: .info, member: .base)
  }
}

extension DSColorFamily {
  init?(tint: some ShapeStyle) {
    guard let style = tint as? DSColorFamilyShapeStyle, style.member == .base else { return nil }
    self = style.family
  }
}
