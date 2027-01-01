import SwiftUI

struct DSCornerSurface: View {
  let cornerStyle: DSCornerStyle
  var padding: CGFloat = 0
  let fill: DSAppearanceColor
  var outline: DSAppearanceColor?
  var lineWidth: CGFloat = 1
  var shadow: DSShadow?

  var body: some View {
    cornerStyle.shape(padding: padding)
      .fill(fill)
      .dsShadow(shadow)
      .overlay {
        if let outline {
          cornerStyle.border(outline, style: StrokeStyle(lineWidth: lineWidth), padding: padding)
        }
      }
  }
}

struct DSCornerContainer: ViewModifier {
  let cornerStyle: DSCornerStyle
  let padding: CGFloat

  func body(content: Content) -> some View {
    let shape = cornerStyle.containerShape(padding: padding)

    content
      .dsRestoresEnvironment(shape == nil)
      .containerShape(shape ?? DSPaddedCapsule(maximumRadius: 0))
      .dsSavesEnvironment()
  }
}

struct DSCornerClip: ViewModifier {
  let cornerStyle: DSCornerStyle
  let padding: CGFloat

  func body(content: Content) -> some View {
    content.clipShape(cornerStyle.shape(padding: padding))
  }
}
