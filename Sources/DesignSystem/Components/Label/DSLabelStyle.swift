import SwiftUI

public struct DSLabelStyle: LabelStyle {
  @Environment(\.labelReservedIconWidth) private var reservedIconWidth

  let iconEdge: HorizontalEdge
  let spacing: CGFloat
  var alignment = VerticalAlignment.firstTextBaseline
  var iconTint: AnyShapeStyle?

  public func makeBody(configuration: Configuration) -> some View {
    if usesSystemLayout {
      Label {
        configuration.title
      } icon: {
        icon(configuration)
      }
      .labelStyle(.titleAndIcon)
      .labelIconToTitleSpacing(spacing)
    } else {
      HStack(alignment: alignment, spacing: spacing) {
        switch iconEdge {
        case .leading:
          icon(configuration)
            .frame(width: reservedIconWidth)
          configuration.title
        case .trailing:
          configuration.title
          icon(configuration)
            .frame(width: reservedIconWidth)
        }
      }
    }
  }

  var usesSystemLayout: Bool {
    iconEdge == .leading && alignment == .firstTextBaseline
  }

  @ViewBuilder
  private func icon(_ configuration: Configuration) -> some View {
    if let iconTint {
      configuration.icon.foregroundStyle(iconTint)
    } else {
      configuration.icon
    }
  }
}

public extension LabelStyle where Self == DSLabelStyle {
  static var ds: Self {
    .init(iconEdge: .leading, spacing: .spacingXXS)
  }

  static func ds(
    iconEdge: HorizontalEdge = .leading,
    spacing: CGFloat = .spacingXXS,
    alignment: VerticalAlignment = .firstTextBaseline
  ) -> Self {
    .init(iconEdge: iconEdge, spacing: spacing, alignment: alignment)
  }

  static func ds(
    iconEdge: HorizontalEdge = .leading,
    spacing: CGFloat = .spacingXXS,
    alignment: VerticalAlignment = .firstTextBaseline,
    iconTint: some ShapeStyle
  ) -> Self {
    .init(iconEdge: iconEdge, spacing: spacing, alignment: alignment, iconTint: AnyShapeStyle(iconTint))
  }

  static func ds(
    status: DSStatus,
    spacing: CGFloat = .spacingXXS,
    alignment: VerticalAlignment = .firstTextBaseline
  ) -> Self {
    .ds(spacing: spacing, alignment: alignment, iconTint: status.symbol)
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let star = Self("star")
  static let chevron = Self("chevron.right")
}

#Preview("Labels") {
  DSThemePreview {
    VStack(alignment: .leading, spacing: .spacingS) {
      Label { Text(verbatim: "Leading icon") } icon: { Image(systemSymbol: .star) }
        .labelStyle(.ds)
      Label { Text(verbatim: "Trailing icon") } icon: { Image(systemSymbol: .chevron) }
        .labelStyle(.ds(iconEdge: .trailing))
      Label { Text(verbatim: "Warning") } icon: { Image(systemSymbol: .star) }
        .labelStyle(.ds(iconTint: .dsWarning))
      Label {
        VStack(alignment: .leading) {
          Text(verbatim: "Feature")
            .font(.headline)
          Text(verbatim: "A title and a description under it.")
            .foregroundStyle(.dsLabel.secondary)
        }
      } icon: {
        Image(systemSymbol: .star)
          .font(.title)
      }
      .labelStyle(.ds(spacing: .spacingS, alignment: .top, iconTint: .dsAccent))
    }
  }
}
#endif
