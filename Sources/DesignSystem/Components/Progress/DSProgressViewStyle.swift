import SwiftUI

public struct DSProgressViewStyle: ProgressViewStyle {
  @Environment(\.labelsVisibility) private var labelsVisibility

  let tint: AnyShapeStyle?

  public func makeBody(configuration: Configuration) -> some View {
    if Self.losesColorWhenInactive, let fraction = configuration.fractionCompleted {
      VStack(alignment: .leading, spacing: 0) {
        if labelsVisibility != .hidden {
          configuration.label
        }
        DSProgressBar(fraction: fraction, tint: tint ?? AnyShapeStyle(.tint))
        if labelsVisibility != .hidden {
          configuration.currentValueLabel
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
      }
      .accessibilityRepresentation {
        native(configuration)
      }
    } else {
      native(configuration)
    }
  }

  private func native(_ configuration: Configuration) -> some View {
    ProgressView(configuration)
      .progressViewStyle(.linear)
      .dsRestoresEnvironment(tint == nil)
      .tint(tint)
      .dsSavesEnvironment()
  }

  private static var losesColorWhenInactive: Bool {
    #if os(macOS)
    true
    #elseif targetEnvironment(macCatalyst)
    UIDevice.current.userInterfaceIdiom == .mac
    #else
    false
    #endif
  }
}

public extension ProgressViewStyle where Self == DSProgressViewStyle {
  static var dsLinear: Self {
    .dsLinear()
  }

  static func dsLinear(tint: some ShapeStyle = DSAutomaticShapeStyle()) -> Self {
    .init(tint: DSTint(tint)?.style)
  }
}

#if DEBUG
#Preview("Progress") {
  DSThemePreview {
    VStack(spacing: .spacingM) {
      ProgressView(value: 0.6) { Text(verbatim: "Uploading") } currentValueLabel: { Text(verbatim: "60 %") }
        .progressViewStyle(.dsLinear)
      ProgressView(value: 0.8) { Text(verbatim: "Storage") }
        .progressViewStyle(.dsLinear(tint: .dsWarning))
      ProgressView { Text(verbatim: "Loading") }
        .progressViewStyle(.dsLinear)
    }
  }
}
#endif
