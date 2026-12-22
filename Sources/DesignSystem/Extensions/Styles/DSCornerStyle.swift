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

  var buttonBorderShape: ButtonBorderShape {
    switch self {
    case .capsule: .capsule
    case let .fixed(radius): .roundedRectangle(radius: radius)
    case let .concentric(minimum): .roundedRectangle(radius: minimum)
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
