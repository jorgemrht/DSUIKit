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

  private let color: Color?
  #if os(visionOS)
  private var isSoftError = false
  #endif

  init?(_ tint: some ShapeStyle) {
    guard !(tint is DSAutomaticShapeStyle) else { return nil }
    self.init(style: tint)
  }

  private init(style tint: some ShapeStyle) {
    style = AnyShapeStyle(tint)
    family = DSColorFamily(tint: tint)
    color = DSAppearanceColor(tint).color
  }

  static func resolved(_ explicit: Self?, role: ButtonRole?, kind: DSButtonKind, in colors: DSColorTheme) -> Self? {
    #if os(tvOS)
    let usesAccent = explicit == nil ? role != .destructive : explicit?.family == .accent
    if kind.isProminent, usesAccent, colors.accentColors.customBase == nil {
      return nil
    }
    #endif
    if let explicit {
      return explicit
    }
    #if os(visionOS)
    if kind.fillsWithTint, !kind.isProminent {
      return role == .destructive ? .softError : nil
    }
    #else
    if kind.hasSystemBackground, role != .destructive || !kind.tintsDestructiveRole(in: colors) {
      return nil
    }
    #endif
    return Self(style: DSColorFamilyShapeStyle(family: role == .destructive ? .error : .accent, member: .base))
  }

  static func label(
    of tint: Self?,
    role: ButtonRole?,
    kind: DSButtonKind,
    in colors: DSColorTheme,
    needsContrast: Bool = false
  ) -> Color? {
    #if os(tvOS)
    if role == .destructive {
      return nil
    }
    #endif
    if let tint {
      return tint.label(role: role, kind: kind, in: colors)
        ?? tint.contrastingLabel(kind: kind, isNeeded: needsContrast)
    }
    return kind.untintedLabel(role: role, in: colors)
  }

  func label(role: ButtonRole?, kind: DSButtonKind, in colors: DSColorTheme) -> Color? {
    if let label = colors.prominentLabel(on: family, kind) {
      return label
    }
    #if os(visionOS)
    if kind.fillsWithTint, color != nil || role == .destructive {
      return contrastingLabel(in: colors)
    }
    #endif
    return nil
  }

  private func contrastingLabel(kind: DSButtonKind, isNeeded: Bool) -> Color? {
    guard isNeeded, kind.isProminent, let color else { return nil }
    return Color(DSContrastingLabelStyle(background: color))
  }
}

extension EnvironmentValues {
  var prominentLabelNeedsContrast: Bool {
    colorScheme == .dark && colorSchemeContrast == .increased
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

private extension DSButtonKind {
  #if !os(visionOS)
  var hasSystemBackground: Bool {
    self == .bordered || self == .glass
  }

  func tintsDestructiveRole(in colors: DSColorTheme) -> Bool {
    #if os(iOS)
    self == .glass
    #elseif os(macOS)
    false
    #else
    colors.errorColors.customBase != nil
    #endif
  }
  #endif

  func untintedLabel(role: ButtonRole?, in colors: DSColorTheme) -> Color? {
    #if os(iOS)
    guard self == .bordered else { return nil }
    if role == .destructive {
      return colors.errorColors.customBase == nil ? nil : .dsError
    }
    return colors.accentColors.customBase == nil ? nil : .dsAccent
    #elseif os(macOS)
    return self == .glass && role == .destructive ? .dsError : nil
    #else
    return nil
    #endif
  }
}

#if !os(macOS) && !os(visionOS)
extension DSTint {
  func destructiveLabel(in colors: DSColorTheme) -> AnyShapeStyle? {
    family == .error && colors.errorColors.customBase == nil ? nil : style
  }
}
#endif

#if os(visionOS)
private extension DSTint {
  static var softError: Self {
    var tint = Self(style: DSColorFamilyShapeStyle.dsError.background)
    tint.isSoftError = true
    return tint
  }

  func contrastingLabel(in colors: DSColorTheme) -> Color {
    if isSoftError, let label = colors.errorColors.label {
      return label
    }
    return Color(DSContrastingLabelStyle(background: color))
  }
}
#endif
