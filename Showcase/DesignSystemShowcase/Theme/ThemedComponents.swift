import DSUIKit
import SwiftUI

struct ThemedComponents: View {
  @State private var reminders = true
  @State private var guest = ""

  var body: some View {
    VStack(alignment: .leading, spacing: .spacingS) {
      VStack(alignment: .leading, spacing: .spacingXXXS) {
        Text(.themeSampleHeadline)
          .font(.headline)
          .foregroundStyle(.dsLabel)
        Text(.themeSampleSubtitle)
          .foregroundStyle(.dsLabel.secondary)
      }

      HStack(spacing: .spacingXS) {
        Button(.themeSampleBook) {}
          .buttonStyle(.dsPrimary)
        Button(.themeSampleLater) {}
          .buttonStyle(.dsSecondary)
      }

      Button(.themeSampleCancelTrip, role: .destructive) {}
        .buttonStyle(.dsSecondary)

      VStack(alignment: .leading, spacing: .spacingXXXS) {
        Text(.themeSampleCardTitle)
          .font(.headline)
        Text(.themeSampleCardBody)
          .foregroundStyle(.dsLabel.secondary)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .dsCard(.filled)

      DSBanner(.themeSampleBanner, variant: .success, systemSymbol: .success)

      Toggle(isOn: $reminders) { Text(.themeSampleReminders) }
        .toggleStyle(.dsSwitch)

      TextField(.themeSampleGuestPlaceholder, text: $guest)
        .dsTextField(.bordered, title: .themeSampleGuest, message: .themeSampleGuestMessage)

      Text(.themeSampleInverse)
        .foregroundStyle(.dsInverseLabel)
        .padding(.horizontal, .spacingS)
        .padding(.vertical, .spacingXXS)
        .background(.dsInverseBackground, in: .capsule)
    }
    .padding(.spacingS)
    .background(.dsBackground, in: .rect(cornerRadius: .cornerRadiusXL))
    .overlay {
      RoundedRectangle(cornerRadius: .cornerRadiusXL).stroke(.dsSeparator)
    }
  }
}
