import dsUIkit
import SwiftUI

struct ShowcaseCaption: View {
  let text: LocalizedStringResource

  init(_ text: LocalizedStringResource) {
    self.text = text
  }

  var body: some View {
    Text(text)
      .font(.caption)
      .foregroundStyle(.dsLabel.secondary)
  }
}
