import SwiftUI

extension AttributedString {
  @MainActor
  func announce(priority: AttributeScopes.AccessibilityAttributes.AnnouncementPriorityAttribute.Value = .default) {
    var announcement = self
    announcement.accessibilitySpeechAnnouncementPriority = priority
    AccessibilityNotification.Announcement(announcement).post()
  }
}

extension LocalizedStringResource {
  @MainActor
  func announce(
    after status: LocalizedStringResource? = nil,
    in locale: Locale,
    priority: AttributeScopes.AccessibilityAttributes.AnnouncementPriorityAttribute.Value = .default
  ) {
    announcement(after: status, in: locale).announce(priority: priority)
  }

  func announcement(after status: LocalizedStringResource?, in locale: Locale) -> AttributedString {
    let message = localized(in: locale)
    guard let status else { return message }
    return status.localized(in: locale) + AttributedString(", ") + message
  }

  private func localized(in locale: Locale) -> AttributedString {
    var resource = self
    resource.locale = locale
    return AttributedString(localized: resource)
  }
}
