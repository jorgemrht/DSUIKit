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
    shape(padding: 0)
  }

  func shape(padding: CGFloat) -> AnyShape {
    switch self {
    case .capsule: AnyShape(DSPaddedCapsule(padding: padding))
    case let .fixed(radius): AnyShape(RoundedRectangle(cornerRadius: radius))
    case let .concentric(minimum): AnyShape(ConcentricRectangle(minimumRadius: minimum))
    }
  }

  @ViewBuilder
  func border(_ content: some ShapeStyle, style: StrokeStyle, padding: CGFloat = 0) -> some View {
    switch self {
    case .capsule:
      DSPaddedCapsule(padding: padding).strokeBorder(content, style: style)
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

struct DSPaddedCapsule: InsettableShape {
  let padding: CGFloat
  var inset: CGFloat = 0

  static func maximumRadius(padding: CGFloat) -> CGFloat {
    padding > 0 ? padding * 2.squareRoot() / (2.squareRoot() - 1) : .infinity
  }

  func path(in rect: CGRect) -> Path {
    let maximumRadius = Self.maximumRadius(padding: padding)
    let bounds = rect.insetBy(dx: inset, dy: inset)
    guard min(rect.width, rect.height) / 2 > maximumRadius else { return Capsule().path(in: bounds) }
    return RoundedRectangle(cornerRadius: maximumRadius - inset).path(in: bounds)
  }

  func inset(by amount: CGFloat) -> Self {
    Self(padding: padding, inset: inset + amount)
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
  func dsCornerStyle(_ style: DSCornerStyle?) -> some View {
    environment(\.dsCornerStyle, style)
  }
}

extension ConcentricRectangle {
  init(minimumRadius: CGFloat) {
    self.init(corners: .concentric(minimum: .fixed(minimumRadius)), isUniform: true)
  }
}
