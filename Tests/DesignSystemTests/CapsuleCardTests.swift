@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct CapsuleCardTests {
  @Test(arguments: [CGFloat.spacingXS, .spacingM, .spacingXL], [CGFloat(60), 300, 900])
  func `a capsule never reaches the corners of a content with padding`(padding: CGFloat, height: CGFloat) {
    let bounds = CGRect(x: 0, y: 0, width: 360, height: height + 2 * padding)
    let content = bounds.insetBy(dx: padding + 0.5, dy: padding + 0.5)
    let path = DSPaddedCapsule(padding: padding).path(in: bounds)

    for x in [content.minX, content.maxX] {
      for y in [content.minY, content.maxY] {
        #expect(path.contains(CGPoint(x: x, y: y)))
      }
    }
  }

  @Test(arguments: [(CGFloat.spacingM, CGFloat(90)), (0, 90), (0, 400)])
  func `a low card, or one without padding, keeps apple's capsule`(padding: CGFloat, height: CGFloat) {
    let bounds = CGRect(x: 0, y: 0, width: 360, height: height)
    #expect(DSPaddedCapsule(padding: padding).path(in: bounds) == Capsule().path(in: bounds))
    #expect(DSPaddedCapsule(padding: padding).inset(by: 1).path(in: bounds) == Capsule().inset(by: 1).path(in: bounds))
  }

  @Test func `a tall capsule card draws the corners of its content`() throws {
    let content = Color.green.dsCard(.bordered, cornerStyle: .capsule)
    let card = try Rendering(content, width: 300, height: 400)

    for x in [CGFloat(0.09), 0.91] {
      for y in [CGFloat(0.0675), 0.9325] {
        let color = card.color(x: x, y: y)
        #expect(color[1] > color[0] + 60)
      }
    }
  }
}
