@testable import DSUIKit
import SwiftUI
import Testing

@MainActor
struct CardContainerShapeTests {
  @Test(arguments: [DSCornerStyle.fixed(60), .capsule])
  func `a concentric shape in a card follows the corners of the card`(cornerStyle: DSCornerStyle) throws {
    let card = Color.green
      .clipShape(ConcentricRectangle())
      .dsCard(.background, cornerStyle: cornerStyle, padding: 10)
    let drawn = try Rendering(card, width: 200, height: 200)

    for x in [CGFloat(0.07), 0.93] {
      for y in [CGFloat(0.07), 0.93] {
        #expect(!isGreen(drawn.color(x: x, y: y)))
      }
    }
    #expect(isGreen(drawn.color(x: 0.5, y: 0.07)))
    #expect(isGreen(drawn.color(x: 0.07, y: 0.5)))
  }

  @Test func `a concentric card keeps the container shape around it`() throws {
    let card = Color.green
      .clipShape(ConcentricRectangle())
      .dsCard(.background, cornerStyle: .concentric(minimum: 0), padding: 10)
      .containerShape(.rect(cornerRadius: 60))
    let drawn = try Rendering(card, width: 200, height: 200)

    #expect(!isGreen(drawn.color(x: 0.07, y: 0.07)))
    #expect(isGreen(drawn.color(x: 0.5, y: 0.07)))
  }

  #if !os(watchOS)
  @Test(arguments: [DSCornerStyle.capsule, .concentric()])
  func `a card keeps the state of its content when its corners change`(cornerStyle: DSCornerStyle) async throws {
    let log = IdentityLog()
    let window = HostWindow(IdentityReader(log: log, round: 1).dsCard(cornerStyle: .fixed(20)))
    try await window.settle()
    window.show(IdentityReader(log: log, round: 2).dsCard(cornerStyle: cornerStyle))
    try await window.settle()

    #expect(log.rounds == [1, 2])
    #expect(log.identities.count == 1)
  }
  #endif

  private func isGreen(_ color: [Int]) -> Bool {
    color[1] > color[0] + 60
  }
}

#if !os(watchOS)
@MainActor
private final class IdentityLog {
  var identities: Set<UUID> = []
  var rounds: Set<Int> = []
}

private struct IdentityReader: View {
  @State private var identity = UUID()

  let log: IdentityLog
  let round: Int

  var body: some View {
    let _ = log.identities.insert(identity)
    let _ = log.rounds.insert(round)
    Color.clear
  }
}
#endif
