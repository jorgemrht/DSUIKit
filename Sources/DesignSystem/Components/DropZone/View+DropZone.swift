import CoreTransferable
import SwiftUI

#if !os(tvOS) && !os(watchOS)

public extension View {
  func dsDropZone<Item: Transferable>(
    for type: Item.Type = Item.self,
    isEnabled: Bool = true,
    cornerStyle: DSCornerStyle? = nil,
    padding: CGFloat = .spacingM,
    action: @escaping ([Item], DropSession) -> Void
  ) -> some View {
    modifier(
      DSDropZoneModifier(
        isEnabled: isEnabled,
        cornerStyle: cornerStyle,
        padding: padding,
        action: action
      )
    )
  }
}

struct DSDropZoneModifier<Item: Transferable>: ViewModifier {
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle
  @State private var isTargeted = false

  let isEnabled: Bool
  let cornerStyle: DSCornerStyle?
  let padding: CGFloat
  let action: ([Item], DropSession) -> Void

  func body(content: Content) -> some View {
    let cornerStyle = DSCornerStyle.resolved(cornerStyle, inherited: inheritedCornerStyle, default: .card)

    content
      .padding(padding)
      .overlay {
        cornerStyle
          .border(
            isTargeted ? AnyShapeStyle(.dsAccent) : AnyShapeStyle(.dsLabel.secondary),
            style: StrokeStyle(lineWidth: 1.5, dash: [5])
          )
          .allowsHitTesting(false)
      }
      .contentShape(cornerStyle.shape)
      .dropDestination(for: Item.self, isEnabled: isEnabled, action: action)
      .onDropSessionUpdated { session in
        isTargeted = DSDropZonePhase.isTargeted(session.phase)
      }
  }
}

enum DSDropZonePhase {
  static func isTargeted(_ phase: DropSession.Phase) -> Bool {
    switch phase {
    case .entering, .active: true
    default: false
    }
  }
}

#if DEBUG
#Preview("Drop zone") {
  DSThemePreview {
    Text(verbatim: "Drop a link here")
      .frame(maxWidth: .infinity)
      .dsDropZone(for: URL.self) { _, _ in }
  }
}
#endif

#endif
