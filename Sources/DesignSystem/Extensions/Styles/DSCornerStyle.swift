import SwiftUI

public enum DSCornerStyle: Sendable, Hashable {
  case capsule
  case fixed(CGFloat)
  case concentric(minimum: CGFloat = .cornerRadiusM)
}

extension DSCornerStyle {
  static let card = Self.fixed(.cornerRadiusL)

  static func resolved(
    _ explicit: DSCornerStyle?,
    inherited: DSCornerStyle?,
    default defaultStyle: DSCornerStyle
  ) -> DSCornerStyle {
    explicit ?? inherited ?? defaultStyle
  }

  var shape: AnyShape {
    switch self {
    case .capsule: AnyShape(Capsule())
    case let .fixed(radius): AnyShape(RoundedRectangle(cornerRadius: radius))
    case let .concentric(minimum): AnyShape(ConcentricRectangle(minimumRadius: minimum))
    }
  }

  @ViewBuilder
  func border(_ content: some ShapeStyle, style: StrokeStyle) -> some View {
    switch self {
    case .capsule:
      Capsule().strokeBorder(content, style: style)
    case let .fixed(radius):
      RoundedRectangle(cornerRadius: radius).strokeBorder(content, style: style)
    case .concentric:
      shape.stroke(content, style: style.doubled).clipShape(shape)
    }
  }

  var buttonBorderShape: ButtonBorderShape {
    switch self {
    case .capsule: .capsule
    case let .fixed(radius): .roundedRectangle(radius: radius)
    case let .concentric(minimum): .roundedRectangle(radius: minimum)
    }
  }
}

private extension StrokeStyle {
  var doubled: Self {
    var style = self
    style.lineWidth *= 2
    return style
  }
}

public extension EnvironmentValues {
  @Entry var dsCornerStyle: DSCornerStyle?
}

public extension View {
  /// Sets the corners of the buttons, cards, fields and text areas below. Fields and text areas follow it only on macOS.
  func dsCornerStyle(_ style: DSCornerStyle?) -> some View {
    environment(\.dsCornerStyle, style)
  }
}

extension ConcentricRectangle {
  init(minimumRadius: CGFloat) {
    self.init(corners: .concentric(minimum: .fixed(minimumRadius)), isUniform: true)
  }
}
