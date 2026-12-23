#if !os(tvOS) && !os(watchOS)
import Foundation

public struct DSFeedback<Topic: Hashable>: Equatable {
  public let topic: Topic
  public let message: String
  public let email: String?
  public let includesDeviceInformation: Bool

  public init(topic: Topic, message: String, email: String?, includesDeviceInformation: Bool) {
    self.topic = topic
    self.message = message
    self.email = email
    self.includesDeviceInformation = includesDeviceInformation
  }
}

extension DSFeedback: Sendable where Topic: Sendable {}

public struct DSFeedbackTopic<ID: Hashable>: Identifiable {
  public let id: ID
  public let title: LocalizedStringResource
  public let messagePrompt: LocalizedStringResource
  public let systemSymbol: DSSystemSymbol

  public init(
    id: ID,
    title: LocalizedStringResource,
    messagePrompt: LocalizedStringResource,
    systemSymbol: DSSystemSymbol
  ) {
    self.id = id
    self.title = title
    self.messagePrompt = messagePrompt
    self.systemSymbol = systemSymbol
  }
}

extension DSFeedbackTopic: Sendable where ID: Sendable {}

public struct DSFeedbackSymbols: Sendable {
  public let close: DSSystemSymbol
  public let send: DSSystemSymbol

  public init(close: DSSystemSymbol, send: DSSystemSymbol) {
    self.close = close
    self.send = send
  }
}

public struct DSFeedbackTexts: Sendable {
  public let title: LocalizedStringResource
  public let topicTitle: LocalizedStringResource
  public let emailPrompt: LocalizedStringResource
  public let emailHint: LocalizedStringResource
  public let invalidEmail: LocalizedStringResource
  public let deviceInformationTitle: LocalizedStringResource
  public let deviceInformationHint: LocalizedStringResource
  public let closeButtonTitle: LocalizedStringResource
  public let sendButtonTitle: LocalizedStringResource
  public let sending: LocalizedStringResource
  public let discard: DSFeedbackDiscardTexts
  public let failure: DSFeedbackFailureTexts

  public init(
    title: LocalizedStringResource,
    topicTitle: LocalizedStringResource,
    emailPrompt: LocalizedStringResource,
    emailHint: LocalizedStringResource,
    invalidEmail: LocalizedStringResource,
    deviceInformationTitle: LocalizedStringResource,
    deviceInformationHint: LocalizedStringResource,
    closeButtonTitle: LocalizedStringResource,
    sendButtonTitle: LocalizedStringResource,
    sending: LocalizedStringResource,
    discard: DSFeedbackDiscardTexts,
    failure: DSFeedbackFailureTexts
  ) {
    self.title = title
    self.topicTitle = topicTitle
    self.emailPrompt = emailPrompt
    self.emailHint = emailHint
    self.invalidEmail = invalidEmail
    self.deviceInformationTitle = deviceInformationTitle
    self.deviceInformationHint = deviceInformationHint
    self.closeButtonTitle = closeButtonTitle
    self.sendButtonTitle = sendButtonTitle
    self.sending = sending
    self.discard = discard
    self.failure = failure
  }
}

public struct DSFeedbackDiscardTexts: Sendable {
  public let title: LocalizedStringResource
  public let discardButtonTitle: LocalizedStringResource
  public let keepEditingButtonTitle: LocalizedStringResource

  public init(
    title: LocalizedStringResource,
    discardButtonTitle: LocalizedStringResource,
    keepEditingButtonTitle: LocalizedStringResource
  ) {
    self.title = title
    self.discardButtonTitle = discardButtonTitle
    self.keepEditingButtonTitle = keepEditingButtonTitle
  }
}

public struct DSFeedbackFailureTexts: Sendable {
  public let title: LocalizedStringResource
  public let message: LocalizedStringResource
  public let dismissButtonTitle: LocalizedStringResource

  public init(
    title: LocalizedStringResource,
    message: LocalizedStringResource,
    dismissButtonTitle: LocalizedStringResource
  ) {
    self.title = title
    self.message = message
    self.dismissButtonTitle = dismissButtonTitle
  }
}
#endif
