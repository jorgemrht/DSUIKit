#if !os(tvOS) && !os(watchOS)
import SwiftUI

public struct DSGroupBoxStyle: GroupBoxStyle {
  let variant: DSCardVariant?
  let cornerStyle: DSCornerStyle?
  let padding: CGFloat
  let appearance: DSCardAppearance?
  let showsBorder: Bool

  public func makeBody(configuration: Configuration) -> some View {
    DSCard(
      content: VStack(alignment: .leading, spacing: .spacingXXS) {
        configuration.label
          .font(.headline)
        configuration.content
      },
      variant: variant,
      cornerStyle: cornerStyle,
      padding: padding,
      appearance: appearance,
      showsBorder: showsBorder,
      isGroupBox: true
    )
  }
}

public extension GroupBoxStyle where Self == DSGroupBoxStyle {
  static var ds: Self {
    .ds()
  }

  static func ds(
    _ variant: DSCardVariant? = nil,
    cornerStyle: DSCornerStyle? = nil,
    padding: CGFloat = .cardPadding,
    appearance: DSCardAppearance? = nil,
    showsBorder: Bool = false
  ) -> Self {
    .init(
      variant: variant,
      cornerStyle: cornerStyle,
      padding: padding,
      appearance: appearance,
      showsBorder: showsBorder
    )
  }
}

#if DEBUG
#Preview("Group boxes") {
  DSThemePreview {
    VStack(spacing: .spacingM) {
      ForEach(DSCardVariant.allCases, id: \.self) { variant in
        GroupBox {
          Text(verbatim: "Content")
            .frame(maxWidth: .infinity, alignment: .leading)
        } label: {
          Text(verbatim: "Title")
        }
        .groupBoxStyle(.ds(variant))
      }
    }
  }
}
#endif
#endif
