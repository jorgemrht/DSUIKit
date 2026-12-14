import SwiftUI

#if !os(macOS)
struct DSCheckboxButtonStyle: ButtonStyle {
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @ScaledMetric(relativeTo: .body) private var side: CGFloat = 22

  let isOn: Bool
  let tint: AnyShapeStyle

  func makeBody(configuration: Configuration) -> some View {
    HStack(spacing: .spacingS) {
      box
        .opacity(isEnabled ? 1 : .opacityDisabledControl)
        .accessibilityHidden(true)
      configuration.label
        .foregroundStyle(isEnabled ? AnyShapeStyle(.dsLabel) : AnyShapeStyle(.dsLabel.tertiary))
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .frame(minHeight: .controlSizeS)
    .contentShape(.rect)
    .dsFocusEffect(.rect(cornerRadius: .cornerRadiusS))
    .animation(reduceMotion ? nil : .snappy, value: isOn)
  }

  private var box: some View {
    RoundedRectangle(cornerRadius: .cornerRadiusXS)
      .fill(isOn ? tint : AnyShapeStyle(.clear))
      .overlay {
        RoundedRectangle(cornerRadius: .cornerRadiusXS)
          .strokeBorder(isOn ? AnyShapeStyle(.clear) : AnyShapeStyle(.dsLabel.tertiary), lineWidth: Self.borderWidth)
      }
      .overlay {
        DSCheckmark()
          .trim(from: 0, to: isOn ? 1 : 0)
          .stroke(.dsAccent.prominentLabel, style: StrokeStyle(lineWidth: side / 11, lineCap: .round, lineJoin: .round))
          .padding(side * 0.22)
      }
      .frame(width: side, height: side)
  }

  static let borderWidth: CGFloat = 1.5
}

struct DSCheckmark: Shape {
  func path(in rect: CGRect) -> Path {
    var path = Path()
    path.move(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.55))
    path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.38, y: rect.maxY))
    path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
    return path
  }
}
#endif
