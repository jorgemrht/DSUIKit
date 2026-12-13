import dsUIkit
import Observation
import SwiftUI

enum SignUpField: Hashable, CaseIterable {
  case name
  case email
  case password
}

@Observable
@MainActor
final class SignUpModel {
  static let minimumPasswordLength = 8

  var name = ""
  var email = ""
  var password = ""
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
    validation.validate(.name, name, using: nameRule)
    validation.validate(.email, email, using: emailRule)
    validation.validate(.password, password, using: passwordRule)
    isSubmitted = !validation.hasErrors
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
          .dsTextField(.bordered, title: .formsName)
          .dsField(SignUpField.name, value: model.name, validator: model.nameRule)

        TextField(.formsEmail, text: $model.email)
          .dsTextField(.bordered, title: .formsEmail)
          .dsField(SignUpField.email, value: model.email, validator: model.emailRule)

        SecureField(.formsPassword, text: $model.password)
          .dsTextField(.bordered, title: .formsPassword)
          .dsField(
            SignUpField.password,
            value: model.password,
            validator: model.passwordRule,
            onSubmit: submit
          )
      } header: {
        Text(.formsCreateAccount)
      } footer: {
        Text(model.isSubmitted ? .formsAccountCreated : .formsReturnHint)
      }

      Section {
        Button(.formsSignUp, action: submit)
          .buttonStyle(.dsPrimary)
          .buttonSizing(.flexible)
      }
    }
    .formStyle(.ds)
    .dsForm(
      validation: $model.validation,
      focus: $focus,
      keyboardToolbar: DSFormKeyboardToolbar(
        previous: .formsToolbarPrevious,
        next: .formsToolbarNext,
        done: .formsToolbarDone
      )
    )
  }

  private func submit() {
    focus = model.submit()
  }
}
