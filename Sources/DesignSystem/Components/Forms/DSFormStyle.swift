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
    Form(configuration)
      .formStyle(.grouped)
      .dsGroupedBackground(isSet: theme.colors.setsGroupedBackground)
      .tint(theme.colors.accent)
  }
}

private extension View {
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

extension DSColorTheme {
  var setsGroupedBackground: Bool {
    groupedBackground != DSLibraryColor.groupedBackground
  }
}

public extension FormStyle where Self == DSFormStyle {
  static var ds: DSFormStyle {
    DSFormStyle()
  }
}
