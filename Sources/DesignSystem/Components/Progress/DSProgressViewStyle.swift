import SwiftUI

public struct DSProgressViewStyle: ProgressViewStyle {
  let variant: DSProgressVariant
  let tint: AnyShapeStyle

  public func makeBody(configuration: Configuration) -> some View {
    switch variant {
    case .circular:
      ProgressView(configuration)
        .progressViewStyle(.circular)
        .tint(tint)
    case .linear:
      ProgressView(configuration)
        .progressViewStyle(.linear)
        .tint(tint)
    }
  }
}

enum DSProgressVariant: CaseIterable {
  case circular
  case linear
}

public extension ProgressViewStyle where Self == DSProgressViewStyle {
  static var dsCircular: Self {
    .dsCircular()
  }

  static func dsCircular(tint: some ShapeStyle = .dsAccent) -> Self {
    .init(variant: .circular, tint: AnyShapeStyle(tint))
  }

  static var dsLinear: Self {
    .dsLinear()
  }

  static func dsLinear(tint: some ShapeStyle = .dsAccent) -> Self {
    .init(variant: .linear, tint: AnyShapeStyle(tint))
  }
}

#if DEBUG
#Preview("Progress") {
  DSThemePreview {
    VStack(spacing: .spacingM) {
      ProgressView(value: 0.6) { Text(verbatim: "Uploading") }
        .progressViewStyle(.dsLinear)
      ProgressView { Text(verbatim: "Loading") }
        .progressViewStyle(.dsCircular)
    }
  }
}
#endif
