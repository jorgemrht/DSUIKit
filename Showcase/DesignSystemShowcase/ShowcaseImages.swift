import dsUIkit
import SwiftUI

struct RemoteImageShowcase: View {
  var body: some View {
    ShowcasePage {
      if let url = URL(string: "https://picsum.photos/id/10/400") {
        ShowcaseGroup(title: .remoteImageGroupLoaded) {
          DSRemoteImage(url: url, failureSymbol: .photo, accessibilityLabel: .remoteImageSampleImage)
            .frame(width: 120, height: 120)
        }
      }

      if let url = URL(string: "https://example.com/missing.png") {
        ShowcaseGroup(title: .remoteImageGroupLoadError) {
          DSRemoteImage(url: url, failureSymbol: .photo, accessibilityLabel: .remoteImageSampleImage)
            .frame(width: 120, height: 120)
            .background(.dsBackground.secondary, in: .rect(cornerRadius: .cornerRadiusM))
        }
      }
    }
  }
}
