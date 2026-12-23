import SwiftUI

public struct DSLabeledContentStyle: LabeledContentStyle {
  let variant: DSLabeledContentVariant

  public func makeBody(configuration: Configuration) -> some View {
    switch variant {
    case let .figure(systemSymbol):
      figure(configuration, systemSymbol: systemSymbol)
    case .cardHeader:
      cardHeader(configuration)
    }
  }

  private func figure(_ configuration: Configuration, systemSymbol: DSSystemSymbol?) -> some View {
    HStack(spacing: .spacingXXS) {
      if let systemSymbol {
        Image(systemSymbol: systemSymbol)
          .font(.title3)
          .accessibilityHidden(true)
      }
      VStack(alignment: .leading, spacing: .spacingXXXXS) {
        configuration.content
          .font(.title2.bold())
          .monospacedDigit()
        configuration.label
          .font(.caption2)
          .foregroundStyle(.dsLabel.secondary)
      }
    }
    .accessibilityElement(children: .combine)
  }

  @ViewBuilder
  private func cardHeader(_ configuration: Configuration) -> some View {
    #if os(watchOS)
    ViewThatFits(in: .horizontal) {
      cardHeaderRow(configuration)
      VStack(alignment: .leading, spacing: .spacingXXS) {
        cardHeaderLabel(configuration)
        configuration.content
      }
    }
    #else
    cardHeaderRow(configuration)
    #endif
  }

  private func cardHeaderRow(_ configuration: Configuration) -> some View {
    HStack(spacing: .spacingXXS) {
      cardHeaderLabel(configuration)
      Spacer(minLength: .spacingXXS)
      configuration.content
    }
  }

  private func cardHeaderLabel(_ configuration: Configuration) -> some View {
    configuration.label
      .labelStyle(.ds)
      .font(.caption.weight(.semibold))
      .foregroundStyle(.dsLabel.secondary)
      .accessibilityAddTraits(.isHeader)
  }
}

enum DSLabeledContentVariant: Equatable {
  case figure(systemSymbol: DSSystemSymbol?)
  case cardHeader
}

public extension LabeledContentStyle where Self == DSLabeledContentStyle {
  static var dsFigure: Self {
    .init(variant: .figure(systemSymbol: nil))
  }

  static func dsFigure(systemSymbol: DSSystemSymbol) -> Self {
    .init(variant: .figure(systemSymbol: systemSymbol))
  }

  static var dsCardHeader: Self {
    .init(variant: .cardHeader)
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let devices = Self("iphone")
}

#Preview("Labeled content") {
  DSThemePreview {
    VStack(alignment: .leading, spacing: .spacingM) {
      LabeledContent {
        Text(verbatim: "128")
      } label: {
        Text(verbatim: "Visits today")
      }
      .labeledContentStyle(.dsFigure(systemSymbol: .devices))
      VStack(alignment: .leading, spacing: .spacingXS) {
        LabeledContent {
          Text(verbatim: "3")
        } label: {
          Label { Text(verbatim: "Devices") } icon: { Image(systemSymbol: .devices) }
        }
        .labeledContentStyle(.dsCardHeader)
        Text(verbatim: "Card content")
      }
      .dsCard(.bordered)
    }
  }
}
#endif
