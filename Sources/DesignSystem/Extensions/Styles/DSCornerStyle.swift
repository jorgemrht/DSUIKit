import SwiftUI

public enum DSCornerStyle: Sendable, Hashable {
  case capsule
  case fixed(CGFloat)
  case concentric(minimum: CGFloat = .cornerRadiusM)
}

extension DSCornerStyle {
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

  var buttonShape: AnyShape {
    switch self {
    case let .concentric(minimum): AnyShape(RoundedRectangle(cornerRadius: minimum))
    default: shape
    }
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
