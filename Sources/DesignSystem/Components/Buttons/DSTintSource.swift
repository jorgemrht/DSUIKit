import SwiftUI

public struct DSAutomaticShapeStyle: ShapeStyle {
  public init() {}

  public func resolve(in environment: EnvironmentValues) -> some ShapeStyle {
    DSColorFamilyShapeStyle.dsAccent.resolve(in: environment)
  }
}

struct DSTint {
  let style: AnyShapeStyle
  let family: DSColorFamily?

  init?(_ tint: some ShapeStyle) {
    guard !(tint is DSAutomaticShapeStyle) else { return nil }
    style = AnyShapeStyle(tint)
    family = DSColorFamily(tint: tint)
  }

  private init(family: DSColorFamily) {
    style = AnyShapeStyle(DSColorFamilyShapeStyle(family: family, member: .base))
    self.family = family
  }

  static func resolved(_ explicit: Self?, role: ButtonRole?) -> Self {
    explicit ?? Self(family: role == .destructive ? .error : .accent)
  }
}
