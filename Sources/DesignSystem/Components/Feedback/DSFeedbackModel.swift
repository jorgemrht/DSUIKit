#if !os(tvOS) && !os(watchOS)
import Foundation
import Observation

enum DSFeedbackField: Hashable, CaseIterable {
  case message
  case email
}

@Observable
@MainActor
final class DSFeedbackModel<Topic: Hashable> {
  var topic: Topic?
  var message = ""
  var email = ""
  var includesDeviceInformation: Bool
  var validation = DSFormValidation<DSFeedbackField>()
  var hasFailed = false
  private(set) var isSending = false

  init(topic: Topic?, includesDeviceInformation: Bool) {
    self.topic = topic
    self.includesDeviceInformation = includesDeviceInformation
  }

  var feedback: DSFeedback<Topic>? {
    let message = message.trimmed
    guard let topic, !message.isEmpty, Self.isValidEmail(email) else { return nil }
    let email = email.trimmed
    return DSFeedback(
      topic: topic,
      message: message,
      email: email.isEmpty ? nil : email,
      includesDeviceInformation: includesDeviceInformation
    )
  }

  var canSend: Bool {
    !isSending && feedback != nil
  }

  var hasUnsavedChanges: Bool {
    !message.trimmed.isEmpty || !email.trimmed.isEmpty
  }

  func send(using action: @MainActor (DSFeedback<Topic>) async throws -> Void) async -> Bool {
    guard !isSending, let feedback else { return false }
    isSending = true
    defer { isSending = false }
    do {
      try await action(feedback)
      return true
    } catch {
      hasFailed = true
      return false
    }
  }

  static func isValidEmail(_ email: String) -> Bool {
    let email = email.trimmed
    return email.isEmpty || email.wholeMatch(of: /[^\s@]+@[^\s@.]+(\.[^\s@.]+)+/) != nil
  }
}

private extension String {
  var trimmed: String {
    trimmingCharacters(in: .whitespacesAndNewlines)
  }
}
#endif
