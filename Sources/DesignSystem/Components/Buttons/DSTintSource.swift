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

  #if os(visionOS)
  private let color: Color?
  private var isSoftError = false
  #endif

  init?(_ tint: some ShapeStyle) {
    guard !(tint is DSAutomaticShapeStyle) else { return nil }
    self.init(style: tint)
  }

  private init(style tint: some ShapeStyle) {
    style = AnyShapeStyle(tint)
    family = DSColorFamily(tint: tint)
    #if os(visionOS)
    color = DSAppearanceColor(tint).color
    #endif
  }

  static func resolved(_ explicit: Self?, role: ButtonRole?, kind: DSButtonKind) -> Self? {
    if let explicit {
      return explicit
    }
    #if os(visionOS)
    if kind.fillsWithTint, !kind.isProminent {
      return role == .destructive ? .softError : nil
    }
    #endif
    return Self(style: DSColorFamilyShapeStyle(family: role == .destructive ? .error : .accent, member: .base))
  }

  func label(role: ButtonRole?, kind: DSButtonKind, in colors: DSColorTheme) -> Color? {
    if let label = colors.prominentLabel(on: family, kind) {
      return label
    }
    #if os(visionOS)
    if kind.fillsWithTint, role == .destructive {
      return destructiveLabel(in: colors)
    }
    #endif
    return nil
  }
}

#if os(visionOS)
private extension DSTint {
  static var softError: Self {
    var tint = Self(style: DSColorFamilyShapeStyle.dsError.background)
    tint.isSoftError = true
    return tint
  }

  /// The system draws a destructive label in red over any tint, red included.
  func destructiveLabel(in colors: DSColorTheme) -> Color {
    if isSoftError, let label = colors.errorColors.label {
      return label
    }
    return Color(DSContrastingLabelStyle(background: color))
  }
}

private struct DSContrastingLabelStyle: ShapeStyle, Hashable {
  let background: Color?

  func resolve(in environment: EnvironmentValues) -> Color.Resolved {
    let background = background?.resolve(in: environment)
    let label: Color = if let background, background.opacity > 0.5, DSOnTintShapeStyle.prefersBlack(on: background) {
      .black
    } else {
      .white
    }
    return label.resolve(in: environment)
  }
}
#endif
