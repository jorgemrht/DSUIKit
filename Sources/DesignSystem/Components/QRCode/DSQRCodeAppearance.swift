import SwiftUI

#if !os(watchOS)
public struct DSQRCodeAppearance: Sendable {
  public let modules: DSAppearanceColor
  public let corners: DSAppearanceColor
  public let background: DSAppearanceColor

  public init(
    modules: some ShapeStyle = Color.black,
    background: some ShapeStyle = Color.white
  ) {
    self.init(modules: modules, corners: modules, background: background)
  }

  public init(
    modules: some ShapeStyle = Color.black,
    corners: some ShapeStyle,
    background: some ShapeStyle = Color.white
  ) {
    self.modules = DSAppearanceColor(modules)
    self.corners = DSAppearanceColor(corners)
    self.background = DSAppearanceColor(background)
  }

  public static let `default` = Self()
}
#endif
