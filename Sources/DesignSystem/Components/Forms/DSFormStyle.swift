import SwiftUI

public struct DSFormStyle: FormStyle {
  public init() {}

  public func makeBody(configuration: Configuration) -> some View {
    DSForm(configuration: configuration)
  }
}

private struct DSForm: View {
  @Environment(\.dsTheme) private var theme

  let configuration: FormStyleConfiguration

  var body: some View {
    Form {
      configuration.content
        .dsGroupedRows(isSet: theme.colors.setsGroupedBackgroundSecondary)
    }
    .formStyle(.grouped)
    .dsGroupedBackground(isSet: theme.colors.setsGroupedBackground)
  }
}

private extension View {
  func dsGroupedRows(isSet: Bool) -> some View {
    #if os(tvOS)
    self
    #else
    listRowBackground(isSet ? Rectangle().fill(.dsGroupedBackground.secondary) : nil)
    #endif
  }

  func dsGroupedBackground(isSet: Bool) -> some View {
    #if os(tvOS)
    self
    #else
    dsRestoresEnvironment(!isSet)
      .scrollContentBackground(isSet ? .hidden : .automatic)
      .dsSavesEnvironment()
      .background(isSet ? AnyShapeStyle(.dsGroupedBackground) : AnyShapeStyle(.clear))
    #endif
  }
}

public extension FormStyle where Self == DSFormStyle {
  static var ds: DSFormStyle {
    DSFormStyle()
  }
}
