@testable import DSUIKit
import SwiftUI
import Testing

func rgba(_ color: Color, in colorScheme: ColorScheme = .light, theme: DSTheme = .default) -> [Float] {
  var environment = EnvironmentValues()
  environment.colorScheme = colorScheme
  environment.dsTheme = theme
  let resolved = color.resolve(in: environment)
  return [resolved.red, resolved.green, resolved.blue, resolved.opacity]
}

func rgba(
  _ color: DSAppearanceColor,
  in colorScheme: ColorScheme = .light,
  theme: DSTheme = .default
) throws -> [Float] {
  try rgba(#require(color.color), in: colorScheme, theme: theme)
}

func isClose(_ lhs: [Float], _ rhs: [Float], tolerance: Float = 0.004) -> Bool {
  lhs.count == rhs.count && zip(lhs, rhs).allSatisfy { abs($0 - $1) <= tolerance }
}

func described(_ color: DSAppearanceColor) -> String {
  let name = switch color.value {
  case let .role(role): path(role)
  case .style(.color(.clear)): "none"
  case let .style(style): described(style)
  }
  guard name != "none" else { return name }
  return color.opacity == 1 ? name : name + String(format: "@%.2f", color.opacity)
}

func described(_ style: DSThemeStyle) -> String {
  switch style {
  case let .system(system): "system(\(system))"
  case let .color(color): "color(\(color))"
  case let .role(role): "role(\(path(role)))"
  case .custom: "custom"
  }
}

func path(_ role: DSColorRole) -> String {
  switch role {
  case .label: "dsLabel"
  case .labelSecondary: "dsLabel.secondary"
  case .labelTertiary: "dsLabel.tertiary"
  case .labelQuaternary: "dsLabel.quaternary"
  case .labelQuinary: "dsLabel.quinary"
  case .placeholder: "dsPlaceholder"
  case .link: "dsLink"
  case .background: "dsBackground"
  case .backgroundSecondary: "dsBackground.secondary"
  case .backgroundTertiary: "dsBackground.tertiary"
  case .groupedBackground: "dsGroupedBackground"
  case .groupedBackgroundSecondary: "dsGroupedBackground.secondary"
  case .groupedBackgroundTertiary: "dsGroupedBackground.tertiary"
  case .fill: "dsFill"
  case .fillSecondary: "dsFill.secondary"
  case .fillTertiary: "dsFill.tertiary"
  case .fillQuaternary: "dsFill.quaternary"
  case .fillQuinary: "dsFill.quinary"
  case .separator: "dsSeparator"
  case .separatorOpaque: "dsSeparator.opaque"
  case let .family(family, member): path(family) + path(member)
  case .dimming: "dsDimming"
  case .shadow: "dsShadow"
  }
}

private func path(_ family: DSColorFamily) -> String {
  switch family {
  case .accent: "dsAccent"
  case .error: "dsError"
  case .success: "dsSuccess"
  case .warning: "dsWarning"
  case .info: "dsInfo"
  }
}

private func path(_ member: DSColorFamily.Member) -> String {
  switch member {
  case .base: ""
  case .background: ".background"
  case .label: ".label"
  case .prominentLabel: ".prominentLabel"
  }
}

extension DSSystemSymbol {
  static let testSearch = Self("magnifyingglass")
  static let testClose = Self("xmark")
  static let testStar = Self("star")
  static let testMoon = Self("moon")
  static let testUpdate = Self("arrow.down.app")
}

final class FrameLog {
  var frames: [String: CGRect] = [:]
}

extension View {
  func logsFrame(_ name: String, in log: FrameLog) -> some View {
    background {
      GeometryReader { proxy in
        let _ = log.frames[name] = proxy.frame(in: .global)
        Color.clear
      }
    }
  }
}

struct Pixels: Equatable {
  let bytes: [UInt8]

  static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.bytes.count == rhs.bytes.count && zip(lhs.bytes, rhs.bytes).allSatisfy { abs(Int($0) - Int($1)) <= 2 }
  }
}
