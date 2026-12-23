#if os(visionOS)
import SwiftUI

struct DSBorderlessDestructiveLabel: ViewModifier {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.dsTheme) private var theme

  let symbolStyle: AnyShapeStyle?

  func body(content: Content) -> some View {
    content
      .labelStyle(DSSymbolLabelStyle(symbolStyle: isEnabled ? symbolStyle : nil))
      .dsRestoresEnvironment(!isEnabled)
      .foregroundStyle(theme.colors.setsLabel ? AnyShapeStyle(.dsLabel) : AnyShapeStyle(Color.primary))
      .dsSavesEnvironment()
  }
}

private struct DSSymbolLabelStyle: LabelStyle {
  let symbolStyle: AnyShapeStyle?

  func makeBody(configuration: Configuration) -> some View {
    Label {
      configuration.title
    } icon: {
      configuration.icon
        .dsRestoresEnvironment(symbolStyle == nil)
        .foregroundStyle(symbolStyle ?? AnyShapeStyle(.clear))
        .dsSavesEnvironment()
    }
  }
}
#endif
