import SwiftUI

public extension View {
  func dsKeepsClearOfFold() -> some View {
    modifier(FoldClearanceModifier(hugsContent: false))
  }

  internal func dsBannerKeepsClearOfFold() -> some View {
    modifier(FoldClearanceModifier(hugsContent: true))
  }
}

private struct FoldClearanceModifier: ViewModifier {
  let hugsContent: Bool

  @State private var clearance: FoldClearance?

  func body(content: Content) -> some View {
    FoldClearanceLayout(clearance: clearance, hugsContent: hugsContent) {
      VStack {
        content
      }
    }
    .onGeometryChange(for: FoldMeasure?.self) { proxy in
      Self.foldMeasure(in: proxy)
    } action: { measure in
      clearance = FoldClearance(measure: measure, current: clearance)
    }
  }

  nonisolated private static func foldMeasure(in proxy: GeometryProxy) -> FoldMeasure? {
    #if os(iOS) && !targetEnvironment(macCatalyst)
    guard #available(iOS 27.1, *) else {
      return nil
    }
    return proxy.reservedRegions(kind: .division).first.map { division in
      FoldMeasure(divisionFrame: division.frame, viewSize: proxy.size)
    }
    #else
    return nil
    #endif
  }
}

nonisolated struct FoldMeasure: Equatable {
  let axis: Axis
  let lengthBefore: CGFloat
  let lengthBeforeClear: CGFloat
  let lengthAfterClear: CGFloat
  let divisionLength: CGFloat

  init(divisionFrame: CGRect, viewSize: CGSize) {
    if divisionFrame.height > divisionFrame.width {
      axis = .horizontal
      lengthBefore = max(0, divisionFrame.minX)
      lengthBeforeClear = max(0, divisionFrame.maxX)
      lengthAfterClear = max(0, viewSize.width - lengthBeforeClear)
      divisionLength = divisionFrame.width
    } else {
      axis = .vertical
      lengthBefore = max(0, divisionFrame.minY)
      lengthBeforeClear = max(0, divisionFrame.maxY)
      lengthAfterClear = max(0, viewSize.height - lengthBeforeClear)
      divisionLength = divisionFrame.height
    }
  }

  var viewLength: CGFloat {
    lengthBeforeClear + lengthAfterClear
  }
}

nonisolated struct FoldClearance: Equatable {
  private static let tolerance: CGFloat = 1

  let axis: Axis
  private(set) var margin: CGFloat
  private(set) var contentLength: CGFloat
  private(set) var lengthBefore: CGFloat
  private(set) var isAbandoned = false
  private let naturalLength: CGFloat

  init?(measure: FoldMeasure?, current: FoldClearance?) {
    guard let measure else { return nil }
    guard var current, current.axis == measure.axis else {
      axis = measure.axis
      margin = measure.lengthBeforeClear
      contentLength = measure.lengthAfterClear
      lengthBefore = measure.lengthBefore
      naturalLength = measure.viewLength
      return
    }
    current.update(with: measure)
    self = current
  }

  var keepsContentBefore: Bool {
    lengthBefore > 2 * contentLength
  }

  private mutating func update(with measure: FoldMeasure) {
    guard !isAbandoned else { return }
    if pushesViewBack(measure) {
      isAbandoned = true
      return
    }
    if abs(margin - measure.lengthBeforeClear) >= Self.tolerance {
      margin = measure.lengthBeforeClear
    }
    if abs(contentLength - measure.lengthAfterClear) >= Self.tolerance {
      contentLength = measure.lengthAfterClear
    }
    if abs(lengthBefore - measure.lengthBefore) >= Self.tolerance {
      lengthBefore = measure.lengthBefore
    }
  }

  private func pushesViewBack(_ measure: FoldMeasure) -> Bool {
    let growsWithMargin = abs(measure.viewLength - margin - naturalLength) < Self.tolerance
    let longestUsefulMargin = 2 * (naturalLength + measure.divisionLength)
    return growsWithMargin && measure.lengthBeforeClear > longestUsefulMargin
  }
}

nonisolated struct FoldClearanceLayout: Layout {
  private static let tolerance: CGFloat = 1

  let clearance: FoldClearance?
  var hugsContent = false

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
    guard let content = subviews.first else { return .zero }
    guard let clearance, !clearance.isAbandoned else { return content.sizeThatFits(proposal) }
    let filledLength = filledLength(of: content, in: proposal, along: clearance.axis)
    let size = content.sizeThatFits(contentProposal(
      for: proposal,
      clearance: clearance,
      fillsContainer: filledLength != nil
    ))
    switch clearance.axis {
    case .horizontal:
      return CGSize(width: filledLength ?? size.width + clearance.margin, height: size.height)
    case .vertical:
      return CGSize(width: size.width, height: filledLength ?? size.height + clearance.margin)
    }
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
    guard let content = subviews.first else { return }
    guard let clearance, !clearance.isAbandoned else {
      content.place(at: bounds.origin, proposal: proposal)
      return
    }
    let fillsContainer = filledLength(of: content, in: proposal, along: clearance.axis) != nil
    var origin = bounds.origin
    switch clearance.axis {
    case .horizontal:
      origin.x += offset(in: bounds.width, clearance: clearance, fillsContainer: fillsContainer)
    case .vertical:
      origin.y += offset(in: bounds.height, clearance: clearance, fillsContainer: fillsContainer)
    }
    content.place(at: origin, proposal: contentProposal(
      for: proposal,
      clearance: clearance,
      fillsContainer: fillsContainer
    ))
  }

  private func filledLength(of content: LayoutSubview, in proposal: ProposedViewSize, along axis: Axis) -> CGFloat? {
    guard let length = axis == .horizontal ? proposal.width : proposal.height else { return nil }
    guard hugsContent else { return length }
    let size = content.sizeThatFits(proposal)
    let contentLength = axis == .horizontal ? size.width : size.height
    return contentLength == length || abs(contentLength - length) < Self.tolerance ? length : nil
  }

  private func offset(in length: CGFloat, clearance: FoldClearance, fillsContainer: Bool) -> CGFloat {
    guard fillsContainer else { return clearance.margin }
    return clearance.keepsContentBefore ? 0 : length - clearance.contentLength
  }

  private func contentProposal(
    for proposal: ProposedViewSize,
    clearance: FoldClearance,
    fillsContainer: Bool
  ) -> ProposedViewSize {
    func length(_ proposed: CGFloat) -> CGFloat {
      guard fillsContainer else { return max(0, proposed - clearance.margin) }
      return clearance.keepsContentBefore ? clearance.lengthBefore : clearance.contentLength
    }
    return switch clearance.axis {
    case .horizontal:
      ProposedViewSize(width: proposal.width.map(length), height: proposal.height)
    case .vertical:
      ProposedViewSize(width: proposal.width, height: proposal.height.map(length))
    }
  }
}
