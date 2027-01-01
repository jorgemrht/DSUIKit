#if !os(tvOS) && !os(watchOS)
import SwiftUI

public struct DSFeedbackView<Topic: Hashable>: View {
  @Environment(\.dismiss) private var dismiss
  @State private var model: DSFeedbackModel<Topic>
  @State private var isConfirmingDiscard = false
  @FocusState private var focus: DSFeedbackField?

  private let topics: [DSFeedbackTopic<Topic>]
  private let texts: DSFeedbackTexts
  private let symbols: DSFeedbackSymbols
  private let onSend: @MainActor (DSFeedback<Topic>) async throws -> Void

  public init(
    topics: [DSFeedbackTopic<Topic>],
    texts: DSFeedbackTexts,
    symbols: DSFeedbackSymbols,
    includesDeviceInformation: Bool = true,
    onSend: @escaping @MainActor (DSFeedback<Topic>) async throws -> Void
  ) {
    self.topics = topics
    self.texts = texts
    self.symbols = symbols
    self.onSend = onSend
    _model = State(initialValue: DSFeedbackModel(
      topic: topics.first?.id,
      includesDeviceInformation: includesDeviceInformation
    ))
  }

  public var body: some View {
    NavigationStack {
      form
        .navigationTitle(Text(texts.title))
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
          ToolbarItem(placement: .cancellationAction) {
            closeButton
          }
          ToolbarItem(placement: .confirmationAction) {
            Button(texts.sendButtonTitle, systemSymbol: symbols.send, action: send)
              .disabled(!model.canSend)
          }
        }
    }
    .dsLoading(model.isSending, message: texts.sending, in: Rectangle().scale(2))
    .interactiveDismissDisabled(model.hasUnsavedChanges || model.isSending)
    .alert(Text(texts.failure.title), isPresented: $model.hasFailed) {
      Button(texts.failure.dismissButtonTitle) {}
    } message: {
      Text(texts.failure.message)
    }
    #if os(macOS)
    .presentationSizing(.form)
    #endif
  }

  private var form: some View {
    Form {
      Section {
        topicPicker
      } header: {
        Text(texts.topicTitle)
      }

      Section {
        messageField
      }

      Section {
        emailField
      } footer: {
        Text(texts.emailHint)
      }

      Section {
        Toggle(isOn: $model.includesDeviceInformation) {
          Text(texts.deviceInformationTitle)
        }
        .toggleStyle(.dsSwitch)
      } footer: {
        Text(texts.deviceInformationHint)
      }
    }
    .formStyle(.ds)
    .dsForm(validation: $model.validation, focus: $focus, order: [.email])
    #if os(iOS)
    .scrollDismissesKeyboard(.interactively)
    #endif
  }

  private var topicPicker: some View {
    Picker(selection: $model.topic) {
      ForEach(topics) { topic in
        Label {
          Text(topic.title)
        } icon: {
          Image(systemSymbol: topic.systemSymbol)
            .foregroundStyle(.dsAccent)
        }
        .tag(Topic?.some(topic.id))
      }
    } label: {
      Text(texts.topicTitle)
    }
    .pickerStyle(.inline)
    .labelsHidden()
  }

  private var messageField: some View {
    TextField(text: $model.message, prompt: Text(messagePrompt), axis: .vertical) {
      Text(messagePrompt)
    }
    .labelsHidden()
    .accessibilityLabel(Text(messagePrompt), isEnabled: !model.message.isEmpty)
    .lineLimit(5...)
    .dsTextField(.plain)
    .focused($focus, equals: .message)
  }

  private var emailField: some View {
    TextField(text: $model.email, prompt: Text(texts.emailPrompt)) {
      Text(texts.emailPrompt)
    }
    .labelsHidden()
    .accessibilityLabel(Text(texts.emailPrompt), isEnabled: !model.email.isEmpty)
    .textContentType(.emailAddress)
    .autocorrectionDisabled()
    #if !os(macOS)
      .keyboardType(.emailAddress)
      .textInputAutocapitalization(.never)
    #endif
      .dsTextField(.plain)
      .dsField(DSFeedbackField.email, value: model.email, validator: emailRule)
  }

  private var closeButton: some View {
    Button(texts.closeButtonTitle, systemSymbol: symbols.close, role: .cancel) {
      if model.hasUnsavedChanges {
        isConfirmingDiscard = true
      } else {
        dismiss()
      }
    }
    .disabled(model.isSending)
    #if os(iOS)
    .tint(AnyShapeStyle(.dsLabel))
    #endif
    .confirmationDialog(
      Text(texts.discard.title),
      isPresented: $isConfirmingDiscard,
      titleVisibility: .visible
    ) {
      Button(texts.discard.discardButtonTitle, role: .destructive) {
        dismiss()
      }
      Button(texts.discard.keepEditingButtonTitle, role: .cancel) {}
    }
  }

  private var messagePrompt: LocalizedStringResource {
    topics.first { $0.id == model.topic }?.messagePrompt ?? ""
  }

  private var emailRule: DSValidation<String> {
    let message = texts.invalidEmail
    return DSValidation { DSFeedbackModel<Topic>.isValidEmail($0) ? .valid : .invalid(message) }
  }

  private func send() {
    focus = nil
    Task {
      if await model.send(using: onSend) {
        dismiss()
      }
    }
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let problem = Self("ant.fill")
  static let idea = Self("lightbulb.fill")
  static let close = Self("xmark")
  static let send = Self("paperplane.fill")
}

#Preview("Feedback") {
  DSFeedbackView(
    topics: [
      DSFeedbackTopic(
        id: "problem",
        title: "Something is not working",
        messagePrompt: "What happened, and what did you expect?",
        systemSymbol: .problem
      ),
      DSFeedbackTopic(
        id: "idea",
        title: "An idea",
        messagePrompt: "What would you like to see?",
        systemSymbol: .idea
      )
    ],
    texts: DSFeedbackTexts(
      title: "Send feedback",
      topicTitle: "What is it about?",
      emailPrompt: "Email (optional)",
      emailHint: "Leave your email if you want an answer.",
      invalidEmail: "Enter a valid email",
      deviceInformationTitle: "Include device information",
      deviceInformationHint: "It helps us find the problem.",
      closeButtonTitle: "Close",
      sendButtonTitle: "Send",
      sending: "Sending…",
      discard: DSFeedbackDiscardTexts(
        title: "Discard your feedback?",
        discardButtonTitle: "Discard",
        keepEditingButtonTitle: "Keep editing"
      ),
      failure: DSFeedbackFailureTexts(
        title: "Your feedback was not sent",
        message: "Try again in a moment.",
        dismissButtonTitle: "OK"
      )
    ),
    symbols: DSFeedbackSymbols(close: .close, send: .send),
    onSend: { _ in }
  )
  .dsTheme(.custom)
}
#endif
#endif
