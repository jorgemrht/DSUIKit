import SwiftUI

struct DSProgressBar: View {
  @Environment(\.controlSize) private var controlSize
  @Environment(\.pixelLength) private var pixelLength

  let fraction: Double
  let tint: AnyShapeStyle

  var body: some View {
    let isSmall = controlSize <= .small

    Capsule()
      .fill(.dsFill.secondary)
      .strokeBorder(.dsFill.tertiary, lineWidth: pixelLength)
      .overlay {
        DSProgressFill(fraction: fraction)
          .fill(tint)
      }
      .frame(height: isSmall ? 6 : 8)
      .frame(height: isSmall ? 12 : 20)
      .contentShape(.accessibility, .rect)
  }
}

private nonisolated struct DSProgressFill: Shape {
  let fraction: Double

  func path(in rect: CGRect) -> Path {
    let track = Capsule().path(in: rect)
    let length = max(rect.width * min(max(0, fraction), 1), rect.height / 2)
    return track.intersection(track.offsetBy(dx: length - rect.width, dy: 0))
  }
}
