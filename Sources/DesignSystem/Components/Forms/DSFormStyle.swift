import SwiftUI

public struct DSFormStyle: FormStyle {
  public init() {}

  public func makeBody(configuration: Configuration) -> some View {
    Form(configuration)
      .formStyle(.grouped)
      .dsGroupedBackground()
      .tint(.dsAccent)
  }
}

private extension View {
  @ViewBuilder
  func dsGroupedBackground() -> some View {
    #if os(tvOS)
    self
    #else
    scrollContentBackground(.hidden)
      .background(.dsGroupedBackground)
    #endif
  }
}

public extension FormStyle where Self == DSFormStyle {
  static var ds: DSFormStyle {
    DSFormStyle()
  }
}
