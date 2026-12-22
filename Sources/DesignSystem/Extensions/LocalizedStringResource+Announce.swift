import SwiftUI

extension LocalizedStringResource {
  @MainActor
  func announce(
    in locale: Locale,
    priority: AttributeScopes.AccessibilityAttributes.AnnouncementPriorityAttribute.Value = .default
  ) {
    var message = self
    message.locale = locale
    var announcement = AttributedString(localized: message)
    announcement.accessibilitySpeechAnnouncementPriority = priority
    AccessibilityNotification.Announcement(announcement).post()
  }
}
