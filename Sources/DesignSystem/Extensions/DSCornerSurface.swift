import SwiftUI

struct DSCornerSurface: View {
  let cornerStyle: DSCornerStyle
  let fill: DSAppearanceColor
  var outline: DSAppearanceColor?
  var lineWidth: CGFloat = 1
  var shadow: DSShadow?

  var body: some View {
    cornerStyle.shape
      .fill(fill)
      .dsShadow(shadow)
      .overlay {
        if let outline {
          cornerStyle.border(outline, style: StrokeStyle(lineWidth: lineWidth))
        }
      }
  }
}

struct DSCornerClip: ViewModifier {
  let cornerStyle: DSCornerStyle

  func body(content: Content) -> some View {
    content.clipShape(cornerStyle.shape)
  }
}
