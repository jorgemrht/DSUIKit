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
  @ViewBuilder
  func dsGroupedBackground(isSet: Bool) -> some View {
    #if os(tvOS)
    self
    #else
    if isSet {
      scrollContentBackground(.hidden)
        .background(.dsGroupedBackground)
    } else {
      self
    }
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
