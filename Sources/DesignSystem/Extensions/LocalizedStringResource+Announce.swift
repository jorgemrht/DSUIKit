import SwiftUI

extension LocalizedStringResource {
  @MainActor
  func announce(in locale: Locale) {
    var message = self
    message.locale = locale
    AccessibilityNotification.Announcement(AttributedString(localized: message)).post()
  }
}
