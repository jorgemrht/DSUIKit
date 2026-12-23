import DSUIKit
import SwiftUI

struct ShowcaseOptions<Content: View>: View {
  @ScaledMetric private var minimumWidth: CGFloat
  private let content: Content

  init(minimumWidth: CGFloat = Self.defaultMinimumWidth, @ViewBuilder content: () -> Content) {
    _minimumWidth = ScaledMetric(wrappedValue: minimumWidth)
    self.content = content()
  }

  private static var defaultMinimumWidth: CGFloat {
    #if os(tvOS)
    .controlSizeXL * 2
    #else
    .controlSizeXL + .spacingS
    #endif
  }

  var body: some View {
    ShowcaseOptionsLayout(minimumWidth: minimumWidth, spacing: .spacingS, captionSpacing: .spacingXXXS) {
      content
    }
  }
}

struct ShowcaseOption<Content: View>: View {
  let title: LocalizedStringResource
  @ViewBuilder let content: Content

  var body: some View {
    VStack {
      content
    }
    ShowcaseCaption(title)
      .multilineTextAlignment(.center)
      .layoutValue(key: ShowcaseCaptionKey.self, value: true)
  }
}

private nonisolated struct ShowcaseCaptionKey: LayoutValueKey {
  static let defaultValue = false
}

private nonisolated struct ShowcaseOptionsLayout: Layout {
  let minimumWidth: CGFloat
  let spacing: CGFloat
  let captionSpacing: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
    let options = options(in: subviews)
    let width = width(for: proposal, optionCount: options.count)
    let rows = rows(of: options, width: width)
    let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
    return CGSize(width: width, height: height)
  }

  func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
    let columnWidth = columnWidth(in: bounds.width)
    let proposal = ProposedViewSize(width: columnWidth, height: nil)
    var top = bounds.minY

    for row in rows(of: options(in: subviews), width: bounds.width) {
      for (index, option) in row.options.enumerated() {
        let center = bounds.minX + CGFloat(index) * (columnWidth + spacing) + columnWidth / 2
        option.sample.place(at: CGPoint(x: center, y: top + row.sampleHeight / 2), anchor: .center, proposal: proposal)
        option.caption?.place(
          at: CGPoint(x: center, y: top + row.sampleHeight + captionSpacing),
          anchor: .top,
          proposal: proposal
        )
      }
      top += row.height + spacing
    }
  }

  private func options(in subviews: Subviews) -> [Option] {
    subviews.reduce(into: []) { options, subview in
      if subview[ShowcaseCaptionKey.self], !options.isEmpty {
        options[options.count - 1].caption = subview
      } else {
        options.append(Option(sample: subview))
      }
    }
  }

  private func rows(of options: [Option], width: CGFloat) -> [Row] {
    let columnCount = columnCount(in: width)
    let proposal = ProposedViewSize(width: columnWidth(in: width), height: nil)

    return stride(from: 0, to: options.count, by: columnCount).map { start in
      let options = Array(options[start ..< min(start + columnCount, options.count)])
      let sampleHeight = options.map { $0.sample.sizeThatFits(proposal).height }.max() ?? 0
      let captionHeight = options.compactMap { $0.caption?.sizeThatFits(proposal).height }.max()
      return Row(
        options: options,
        sampleHeight: sampleHeight,
        height: sampleHeight + (captionHeight.map { $0 + captionSpacing } ?? 0)
      )
    }
  }

  private func width(for proposal: ProposedViewSize, optionCount: Int) -> CGFloat {
    if let width = proposal.width, width.isFinite {
      return width
    }
    let count = CGFloat(max(optionCount, 1))
    return count * minimumWidth + (count - 1) * spacing
  }

  private func columnCount(in width: CGFloat) -> Int {
    max(Int((width + spacing) / (minimumWidth + spacing)), 1)
  }

  private func columnWidth(in width: CGFloat) -> CGFloat {
    let count = CGFloat(columnCount(in: width))
    return max((width - (count - 1) * spacing) / count, 0)
  }

  private struct Option {
    let sample: LayoutSubview
    var caption: LayoutSubview?
  }

  private struct Row {
    let options: [Option]
    let sampleHeight: CGFloat
    let height: CGFloat
  }
}

enum ShowcaseControlSize: CaseIterable, Identifiable {
  case mini
  case small
  case regular
  case large
  case extraLarge

  var id: Self {
    self
  }

  var controlSize: ControlSize {
    switch self {
    case .mini: .mini
    case .small: .small
    case .regular: .regular
    case .large: .large
    case .extraLarge: .extraLarge
    }
  }

  var title: LocalizedStringResource {
    switch self {
    case .mini: .optionControlSizeMini
    case .small: .optionControlSizeSmall
    case .regular: .optionControlSizeRegular
    case .large: .optionControlSizeLarge
    case .extraLarge: .optionControlSizeExtraLarge
    }
  }
}

extension DSButtonHierarchy {
  var title: LocalizedStringResource {
    switch self {
    case .primary: .optionHierarchyPrimary
    case .secondary: .optionHierarchySecondary
    case .tertiary: .optionHierarchyTertiary
    }
  }
}

extension DSStatus {
  var title: LocalizedStringResource {
    switch self {
    case .success: .bannersSuccess
    case .warning: .bannersWarning
    case .error: .bannersError
    case .info: .bannersInfo
    }
  }
}
