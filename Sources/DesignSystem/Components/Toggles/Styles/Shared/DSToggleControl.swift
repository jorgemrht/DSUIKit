import SwiftUI

struct DSToggleControlState {
  let isOn: Bool
  let isPressed: Bool
  let isEnabled: Bool
  let appearance: DSToggleAppearance
  let scale: CGFloat

  var track: DSAppearanceColor {
    appearance.trackColor(isOn: isOn, isEnabled: isEnabled)
  }

  var thumb: DSAppearanceColor {
    appearance.thumbColor(isOn: isOn, isEnabled: isEnabled)
  }

  var checkmark: DSAppearanceColor {
    appearance.checkmarkColor(isEnabled: isEnabled)
  }

  var outline: DSAppearanceColor {
    appearance.outlineColor(isOn: isOn, isEnabled: isEnabled)
  }

  var showsGlassThumb: Bool {
    #if os(visionOS)
    false
    #else
    isPressed && isEnabled
    #endif
  }

  var opacity: Double {
    isEnabled ? 1 : appearance.disabledControlOpacity
  }
}

struct DSSwitchMetrics: Equatable {
  let scale: CGFloat

  var trackWidth: CGFloat {
    64 * scale
  }

  var trackHeight: CGFloat {
    28 * scale
  }

  var thumbInset: CGFloat {
    2 * scale
  }

  var restingThumbSize: CGSize {
    CGSize(width: 38 * scale, height: 24 * scale)
  }

  func thumbSize(isPressed: Bool) -> CGSize {
    isPressed ? CGSize(width: 58 * scale, height: 38 * scale) : restingThumbSize
  }
}

struct DSSwitchControl: View {
  let state: DSToggleControlState

  var body: some View {
    let metrics = DSSwitchMetrics(scale: state.scale)
    let alignment: Alignment = state.isOn ? .trailing : .leading

    Capsule()
      .fill(state.track)
      .overlay {
        Capsule().strokeBorder(state.outline, lineWidth: 2)
      }
      .frame(width: metrics.trackWidth, height: metrics.trackHeight)
      .overlay(alignment: alignment) {
        thumb(metrics: metrics) {
          Capsule()
            .fill(state.thumb)
            .opacity(state.showsGlassThumb ? 0 : 1)
        }
      }
      .compositingGroup()
      .opacity(state.opacity)
      .overlay(alignment: alignment) {
        thumb(metrics: metrics) {
          DSSwitchGlassThumb(isPressed: state.showsGlassThumb)
        }
      }
      .accessibilityHidden(true)
  }

  private func thumb(metrics: DSSwitchMetrics, @ViewBuilder content: () -> some View) -> some View {
    let size = metrics.thumbSize(isPressed: state.showsGlassThumb)
    let rest = metrics.restingThumbSize
    return content()
      .frame(width: size.width, height: size.height)
      .frame(width: rest.width, height: rest.height)
      .padding(.horizontal, metrics.thumbInset)
  }
}

private struct DSSwitchGlassThumb: View {
  let isPressed: Bool

  var body: some View {
    #if os(visionOS)
    Color.clear
    #else
    Color.clear
      .glassEffect(isPressed ? .regular : .identity, in: Capsule())
    #endif
  }
}

struct DSCheckboxControl: View {
  let state: DSToggleControlState

  var body: some View {
    let metrics = DSCheckboxMetrics(scale: state.scale)
    let border = DSCheckboxMetrics.borderWidth

    RoundedRectangle(cornerRadius: .cornerRadiusXS)
      .fill(state.isOn ? state.track : .clear)
      .overlay {
        RoundedRectangle(cornerRadius: .cornerRadiusXS).strokeBorder(
          state.isOn ? .clear : state.track,
          lineWidth: border
        )
        RoundedRectangle(cornerRadius: .cornerRadiusXS).strokeBorder(state.outline, lineWidth: border)
      }
      .overlay {
        DSCheckmark()
          .trim(from: 0, to: state.isOn ? 1 : 0)
          .stroke(
            state.checkmark,
            style: StrokeStyle(lineWidth: metrics.checkmarkWidth, lineCap: .round, lineJoin: .round)
          )
          .padding(metrics.side * 0.22)
      }
      .frame(width: metrics.side, height: metrics.side)
      .compositingGroup()
      .opacity(state.opacity)
      .accessibilityHidden(true)
  }
}

struct DSCheckboxMetrics {
  let scale: CGFloat

  var side: CGFloat {
    22 * scale
  }

  var checkmarkWidth: CGFloat {
    2 * scale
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
