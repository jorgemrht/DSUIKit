#if !os(tvOS) && !os(watchOS)
import DSUIKit
import SwiftUI

struct FeedbackShowcase: View {
  @State private var isPresented = false
  @State private var failsToSend = false
  @State private var isSent = false

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .showcaseOptions) {
        Toggle(isOn: $failsToSend) { Text(.feedbackFailsToSend) }
          .toggleStyle(.dsSwitch)
      }

      ShowcaseGroup(title: .showcaseExample) {
        Button(.feedbackOpen) {
          isSent = false
          isPresented = true
        }
        .buttonStyle(.dsPrimary)
        .buttonSizing(.flexible)

        if isSent {
          Label(.feedbackSent, systemSymbol: .success)
            .labelStyle(.ds(status: .success))
        }
      }
    }
    .sheet(isPresented: $isPresented) {
      DSFeedbackView(
        topics: FeedbackTopic.allCases.map(\.topic),
        texts: .showcase,
        symbols: DSFeedbackSymbols(close: .close, send: .send),
        onSend: send
      )
    }
  }

  private func send(_: DSFeedback<FeedbackTopic>) async throws {
    try await Task.sleep(for: .seconds(1))
    if failsToSend {
      throw URLError(.notConnectedToInternet)
    }
    isSent = true
  }
}

private enum FeedbackTopic: CaseIterable {
  case problem
  case idea
  case other

  var topic: DSFeedbackTopic<Self> {
    switch self {
    case .problem:
      DSFeedbackTopic(
        id: self,
        title: .feedbackTopicProblem,
        messagePrompt: .feedbackPromptProblem,
        systemSymbol: .problem
      )
    case .idea:
      DSFeedbackTopic(id: self, title: .feedbackTopicIdea, messagePrompt: .feedbackPromptIdea, systemSymbol: .idea)
    case .other:
      DSFeedbackTopic(
        id: self,
        title: .feedbackTopicOther,
        messagePrompt: .feedbackPromptOther,
        systemSymbol: .comment
      )
    }
  }
}

private extension DSFeedbackTexts {
  static let showcase = DSFeedbackTexts(
    title: .feedbackTitle,
    topicTitle: .feedbackTopicTitle,
    emailPrompt: .feedbackEmailPrompt,
    emailHint: .feedbackEmailHint,
    invalidEmail: .feedbackEmailInvalid,
    deviceInformationTitle: .feedbackDeviceTitle,
    deviceInformationHint: .feedbackDeviceHint,
    closeButtonTitle: .feedbackClose,
    sendButtonTitle: .feedbackSend,
    sending: .feedbackSending,
    discard: DSFeedbackDiscardTexts(
      title: .feedbackDiscardTitle,
      discardButtonTitle: .feedbackDiscardConfirm,
      keepEditingButtonTitle: .feedbackDiscardKeepEditing
    ),
    failure: DSFeedbackFailureTexts(
      title: .feedbackFailureTitle,
      message: .feedbackFailureMessage,
      dismissButtonTitle: .feedbackFailureDismiss
    )
  )
}
#endif
