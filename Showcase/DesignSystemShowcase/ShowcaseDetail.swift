import DSUIKit
import SwiftUI

struct ShowcaseDetail: View {
  @Environment(\.locale) private var locale
  let selection: ShowcaseSection?

  var body: some View {
    if let selection {
      selection.destination
        .navigationTitle(Text(selection.title.resolved(in: locale)))
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    } else {
      ContentUnavailableView {
        Text(.rootPickComponent)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(.dsBackground)
    }
  }
}
