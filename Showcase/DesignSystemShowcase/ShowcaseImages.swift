import DSUIKit
import SwiftUI

struct RemoteImageShowcase: View {
  private static let landscapeURL = URL(string: "https://picsum.photos/id/10/600/400")
  private static let missingURL = URL(string: "https://example.com/missing.png")

  var body: some View {
    ShowcasePage {
      if let url = Self.landscapeURL {
        ShowcaseGroup(title: .remoteImageGroupLoaded) {
          DSRemoteImage(url: url, failureSymbol: .photo, accessibilityLabel: .remoteImageSampleImage)
            .frame(width: Self.side, height: Self.side)
            .background(.dsBackground.secondary, in: .rect(cornerRadius: .cornerRadiusM))
        }

        ShowcaseGroup(title: .remoteImageGroupFill) {
          DSRemoteImage(
            url: url,
            contentMode: .fill,
            failureSymbol: .photo,
            accessibilityLabel: .remoteImageSampleImage
          )
          .frame(width: Self.side, height: Self.side)
          .clipShape(.rect(cornerRadius: .cornerRadiusM))
        }
      }

      if let url = Self.missingURL {
        ShowcaseGroup(title: .remoteImageGroupLoadError) {
          DSRemoteImage(url: url, failureSymbol: .photo, accessibilityLabel: .remoteImageSampleImage)
            .frame(width: Self.side, height: Self.side)
            .background(.dsBackground.secondary, in: .rect(cornerRadius: .cornerRadiusM))
        }

        ShowcaseGroup(title: .remoteImageGroupLoadErrorWithoutSymbol) {
          DSRemoteImage(url: url)
            .frame(width: Self.side, height: Self.side)
            .background(.dsBackground.secondary, in: .rect(cornerRadius: .cornerRadiusM))
        }
      }
    }
  }

  private static let side: CGFloat = 120
}

#if !os(watchOS)
struct QRCodeShowcase: View {
  private static let link = "https://developer.apple.com/design"
  private static let ink = Color(red: 0.2, green: 0.15, blue: 0.55)
  private static let paper = Color(red: 1, green: 0.93, blue: 0.7)
  private static let tooLongText = String(repeating: link, count: 100)

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .qrCodeGroupSquare) {
        DSQRCode(Self.link, label: .qrCodeLabel)
          .frame(maxWidth: Self.side)
      }

      ShowcaseGroup(title: .qrCodeGroupRoundedIcon) {
        DSQRCode(Self.link, label: .qrCodeLabel, variant: .rounded) {
          Image(systemSymbol: .star)
            .resizable()
            .scaledToFit()
            .foregroundStyle(.black)
        }
        .frame(maxWidth: Self.side)
      }

      ShowcaseGroup(title: .qrCodeGroupCircular) {
        DSQRCode(Self.link, label: .qrCodeLabel, variant: .circular)
          .frame(maxWidth: Self.side)
      }

      ShowcaseGroup(title: .qrCodeGroupCorners) {
        DSQRCode(Self.link, label: .qrCodeLabel, variant: .circular, cornerVariant: .circular)
          .frame(maxWidth: Self.side)
        DSQRCode(Self.link, label: .qrCodeLabel, variant: .circular, appearance: .init(corners: Self.ink)) {
          Image(systemSymbol: .star)
            .resizable()
            .scaledToFit()
            .foregroundStyle(.black)
        } cornerIcon: {
          Image(systemSymbol: .filledHeart)
            .resizable()
        }
        .frame(maxWidth: Self.side)
      }

      ShowcaseGroup(title: .qrCodeGroupColors) {
        DSQRCode(Self.link, label: .qrCodeLabel, appearance: .init(corners: Self.ink))
          .frame(maxWidth: Self.side)
        DSQRCode(
          Self.link,
          label: .qrCodeLabel,
          variant: .rounded,
          appearance: .init(modules: Self.ink, corners: .black, background: Self.paper)
        )
        .frame(maxWidth: Self.side)
      }

      ShowcaseGroup(title: .qrCodeGroupTooLong) {
        DSQRCode(Self.tooLongText, label: .qrCodeLabel, failureSymbol: .qrCode)
          .frame(maxWidth: Self.side)
      }
    }
  }

  private static let side: CGFloat = 200
}
#endif
