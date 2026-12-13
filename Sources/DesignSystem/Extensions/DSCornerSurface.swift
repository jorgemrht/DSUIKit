import SwiftUI

struct DSCornerSurface: View {
  let cornerStyle: DSCornerStyle
  let fill: DSAppearanceColor
  var outline: DSAppearanceColor?
  var lineWidth: CGFloat = 1
  var shadow: DSShadow?

  var body: some View {
    let shape = cornerStyle.shape
    shape
      .fill(fill)
      .dsShadow(shadow)
      .overlay {
        if let outline {
          shape.stroke(outline, lineWidth: lineWidth)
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
