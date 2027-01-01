#if !os(tvOS) && !os(watchOS)
@testable import DSUIKit
import Foundation
import Testing

@MainActor
struct FeedbackTests {
  private enum Topic: Hashable {
    case problem
    case idea
  }

  private struct SendError: Error {}

  private func model(
    topic: Topic? = .problem,
    message: String = "It fails",
    email: String = ""
  ) -> DSFeedbackModel<Topic> {
    let model = DSFeedbackModel(topic: topic, includesDeviceInformation: true)
    model.message = message
    model.email = email
    return model
  }

  @Test(arguments: [
    ("", true),
    ("  ", true),
    ("ana@example.com", true),
    (" ana@example.com ", true),
    ("ana.b+c@mail.example.co", true),
    ("ana", false),
    ("ana@example", false),
    ("ana@example.", false),
    ("@example.com", false),
    ("ana@@example.com", false),
    ("ana b@example.com", false)
  ])
  func `only an empty or a complete email is valid`(email: String, isValid: Bool) {
    #expect(DSFeedbackModel<Int>.isValidEmail(email) == isValid)
  }

  @Test(arguments: [
    ("It fails", "", true),
    ("It fails", "ana@example.com", true),
    ("It fails", "ana", false),
    ("", "", false),
    (" \n ", "ana@example.com", false)
  ])
  func `sending needs a message and no invalid email`(message: String, email: String, canSend: Bool) {
    #expect(model(message: message, email: email).canSend == canSend)
  }

  @Test func `sending needs a topic`() {
    #expect(!model(topic: nil).canSend)
  }

  @Test(arguments: [("", "", false), (" \n", " ", false), ("It", "", true), ("", "ana", true)])
  func `only written text counts as unsaved`(message: String, email: String, hasUnsavedChanges: Bool) {
    #expect(model(message: message, email: email).hasUnsavedChanges == hasUnsavedChanges)
  }

  @Test func `the feedback carries what the person chose without the spaces around it`() async {
    let model = model(message: " It fails\n", email: " ana@example.com ")
    model.topic = .idea
    model.includesDeviceInformation = false
    var sent: [DSFeedback<Topic>] = []

    #expect(await model.send { sent.append($0) })
    #expect(sent == [
      DSFeedback(topic: .idea, message: "It fails", email: "ana@example.com", includesDeviceInformation: false)
    ])
    #expect(!model.hasFailed)
    #expect(!model.isSending)
  }

  @Test func `an email left empty is not sent`() {
    let feedback = model(email: " ").feedback
    #expect(feedback != nil)
    #expect(feedback?.email == nil)
  }

  @Test func `a failure keeps the text and allows another try`() async {
    let model = model(email: "ana@example.com")

    #expect(await !model.send { _ in throw SendError() })
    #expect(model.hasFailed)
    #expect(model.message == "It fails")
    #expect(model.email == "ana@example.com")
    #expect(model.canSend)
  }

  @Test func `nothing is sent twice at the same time`() async {
    let model = model()
    var count = 0

    let isSent = await model.send { _ in
      count += 1
      #expect(model.isSending)
      #expect(!model.canSend)
      #expect(await !model.send { _ in count += 1 })
    }
    #expect(isSent)
    #expect(count == 1)
  }

  @Test func `incomplete feedback is not sent`() async {
    var count = 0
    #expect(await !model(message: "").send { _ in count += 1 })
    #expect(count == 0)
  }
}
#endif
