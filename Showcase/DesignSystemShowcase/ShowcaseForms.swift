import DSUIKit
import Observation
import SwiftUI

enum SignUpField: Hashable, CaseIterable {
  case name
  case email
  case password
  case nickname
}

@Observable
@MainActor
final class SignUpModel {
  static let minimumPasswordLength = 8

  var name = ""
  var email = ""
  var password = ""
  var nickname = ""
  var receivesNews = false
  var validation = DSFormValidation<SignUpField>()
  var isSubmitted = false

  let nameRule = DSValidation<String> { name in
    name.trimmingCharacters(in: .whitespaces).isEmpty ? .invalid(.formsEnterName) : .valid
  }

  let emailRule = DSValidation<String>.all([
    DSValidation<String> { $0.isEmpty ? .invalid(.formsEnterEmail) : .valid },
    DSValidation<String> { $0.contains("@") && $0.contains(".") ? .valid : .invalid(.formsInvalidEmail) }
  ])

  let passwordRule = DSValidation<String> { password in
    password.count >= SignUpModel.minimumPasswordLength
      ? .valid
      : .invalid(.formsPasswordLength(count: SignUpModel.minimumPasswordLength))
  }

  func submit() -> SignUpField? {
    validation.validate(.name, value: name, using: nameRule)
    validation.validate(.email, value: email, using: emailRule)
    validation.validate(.password, value: password, using: passwordRule)
    isSubmitted = validation.allValid(in: [.name, .email, .password])
    return validation.firstInvalid
  }
}

struct FormsShowcase: View {
  @State private var model = SignUpModel()
  @FocusState private var focus: SignUpField?

  var body: some View {
    @Bindable var model = model

    Form {
      Section {
        TextField(.formsName, text: $model.name)
          .accessibilityLabel(.formsName, isEnabled: !model.name.isEmpty)
          .dsTextField(.plain)
          .dsField(SignUpField.name, value: model.name, validator: model.nameRule)

        TextField(.formsEmail, text: $model.email)
          .accessibilityLabel(.formsEmail, isEnabled: !model.email.isEmpty)
          .dsTextField(.plain)
          .dsField(SignUpField.email, value: model.email, validator: model.emailRule)

        SecureField(.formsPassword, text: $model.password)
          .accessibilityLabel(.formsPassword, isEnabled: !model.password.isEmpty)
          .dsTextField(.plain)
          .dsField(
            SignUpField.password,
            value: model.password,
            validator: model.passwordRule
          )
      } header: {
        Text(.formsCreateAccount)
      } footer: {
        Text(model.isSubmitted ? .formsAccountCreated : .formsReturnHint)
      }

      Section {
        TextField(.formsNickname, text: $model.nickname)
          .accessibilityLabel(.formsNickname, isEnabled: !model.nickname.isEmpty)
          .dsTextField(.plain)
          .dsField(SignUpField.nickname, onSubmit: submit)

        Toggle(isOn: $model.receivesNews) { Text(.formsReceiveNews) }
          .toggleStyle(.dsSwitch)
      } header: {
        Text(.formsOptional)
      } footer: {
        Text(.formsOptionalHint)
      }

      ShowcaseFormAction(title: .formsSignUp, action: submit)
    }
    .formStyle(.ds)
    .showcasePrimaryAction(.formsSignUp, isHidden: hidesPrimaryAction, action: submit)
    .dsForm(
      validation: $model.validation,
      focus: $focus,
      order: [.name, .email, .password, .nickname],
      keyboardToolbar: DSFormKeyboardToolbar(
        previous: .formsToolbarPrevious,
        next: .formsToolbarNext,
        done: .formsToolbarDone
      )
    )
  }

  private var hidesPrimaryAction: Bool {
    #if os(iOS)
    focus != nil
    #else
    false
    #endif
  }

  private func submit() {
    focus = model.submit()
  }
}

extension View {
  func showcasePrimaryAction(
    _ title: LocalizedStringResource,
    isHidden: Bool = false,
    action: @escaping @MainActor () -> Void
  ) -> some View {
    #if os(watchOS)
    self
    #else
    safeAreaBar(edge: .bottom) {
      if !isHidden {
        ShowcasePrimaryAction(title: title, action: action)
      }
    }
    #endif
  }
}

private struct ShowcasePrimaryAction: View {
  let title: LocalizedStringResource
  let action: @MainActor () -> Void

  var body: some View {
    Button(title, action: action)
      .buttonStyle(.dsPrimary)
      .buttonSizing(.flexible)
      .controlSize(.large)
      .padding(.horizontal, .spacingS)
      .padding(.vertical, .spacingXS)
  }
}

struct ShowcaseFormAction: View {
  let title: LocalizedStringResource
  let action: @MainActor () -> Void

  var body: some View {
    #if os(watchOS)
    Section {
      Button(title, action: action)
        .buttonStyle(.dsPrimary)
        .buttonSizing(.flexible)
        .controlSize(.large)
        .listRowBackground(Color.clear)
    }
    #endif
  }
}
