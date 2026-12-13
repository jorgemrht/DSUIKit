import SwiftUI

public struct DSLabeledContentStyle: LabeledContentStyle {
  private let disclosure: DSSystemSymbol?

  public init(disclosure: DSSystemSymbol? = nil) {
    self.disclosure = disclosure
  }

  public func makeBody(configuration: Configuration) -> some View {
    DSFormRow {
      configuration.label
    } trailing: {
      DSLabeledContentValue(content: configuration.content, disclosure: disclosure)
    }
  }
}

private struct DSLabeledContentValue<Content: View>: View {
  @Environment(\.isEnabled) private var isEnabled

  let content: Content
  let disclosure: DSSystemSymbol?

  var body: some View {
    HStack(spacing: .spacingS) {
      content
        .font(.body)
        .foregroundStyle(DSFormRowColors.value(isEnabled: isEnabled))

      if let disclosure {
        Image(systemSymbol: disclosure)
          .font(.body.weight(.semibold))
          .foregroundStyle(.dsLabel.tertiary)
          .accessibilityHidden(true)
      }
    }
  }
}

public extension LabeledContentStyle where Self == DSLabeledContentStyle {
  static var ds: DSLabeledContentStyle {
    DSLabeledContentStyle()
  }

  static func ds(disclosure: DSSystemSymbol) -> DSLabeledContentStyle {
    DSLabeledContentStyle(disclosure: disclosure)
  }
}
