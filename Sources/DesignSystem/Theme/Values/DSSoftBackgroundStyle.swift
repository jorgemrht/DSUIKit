import SwiftUI

struct DSSoftBackgroundStyle: ShapeStyle, Hashable {
  let base: Color

  func resolve(in environment: EnvironmentValues) -> Color.Resolved {
    base.opacity(Self.opacity(for: environment.colorScheme)).resolve(in: environment)
  }

  private static func opacity(for colorScheme: ColorScheme) -> Double {
    colorScheme == .dark ? 0.24 : 0.12
  }
}
