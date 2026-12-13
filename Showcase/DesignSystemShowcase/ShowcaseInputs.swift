import dsUIkit
import SwiftUI

struct TextFieldsShowcase: View {
  @State private var plain = ""
  @State private var tinted = ShowcaseSample.email
  @State private var bordered = ""
  @State private var underlined = ""

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .textFieldsGroupPlain) {
        TextField(.textFieldsName, text: $plain)
          .dsTextField(.plain, title: .textFieldsName, message: .textFieldsHelperText)
      }

      ShowcaseGroup(title: .textFieldsGroupTinted) {
        TextField(.textFieldsEmail, text: $tinted)
          .dsTextField(
            .tinted,
            title: .textFieldsEmail,
            systemSymbol: .envelope,
            accessory: .clear(
              $tinted,
              title: .textFieldsClear,
              systemSymbol: .clearText
            )
          )
      }

      ShowcaseGroup(title: .textFieldsGroupBorderedError) {
        TextField(.textFieldsPassword, text: $bordered)
          .dsTextField(
            .bordered,
            title: .textFieldsPassword,
            message: .textFieldsPasswordHint(count: SignUpModel.minimumPasswordLength),
            state: .error
          )
      }

      ShowcaseGroup(title: .textFieldsGroupUnderlinedDisabled) {
        TextField(.textFieldsUsername, text: $underlined)
          .dsTextField(.underlined, title: .textFieldsUsername)
          .disabled(true)
      }
    }
  }
}

struct TextAreaShowcase: View {
  private let maxLength = 120
  @State private var notes = ""
  @State private var invalid = ""

  var body: some View {
    ShowcasePage {
      #if os(tvOS) || os(watchOS)
      Text(.textAreaUnavailable)
      #else
      DSTextArea(
        .textAreaNotes,
        text: $notes,
        placeholder: .textAreaPlaceholder,
        message: .textAreaMaxLength(count: maxLength),
        maxLength: maxLength,
        showsCharacterCount: true
      )

      DSTextArea(.textAreaComment, text: $invalid, message: .textAreaRequired, state: .error)
      #endif
    }
  }
}

struct TogglesShowcase: View {
  @State private var notifications = true
  @State private var airplane = false
  @State private var terms = true
  @State private var newsletter = false

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .togglesGroupSwitch) {
        Toggle(isOn: $notifications) { Text(.togglesNotifications) }
          .toggleStyle(.dsSwitch)
        Toggle(isOn: $airplane) { Text(.togglesAirplaneMode) }
          .toggleStyle(.dsSwitch)
      }

      ShowcaseGroup(title: .togglesGroupSwitchDisabled) {
        Toggle(isOn: .constant(true)) { Text(.togglesOn) }
          .toggleStyle(.dsSwitch)
          .disabled(true)
        Toggle(isOn: .constant(false)) { Text(.togglesOff) }
          .toggleStyle(.dsSwitch)
          .disabled(true)
      }

      ShowcaseGroup(title: .togglesGroupCheckbox) {
        Toggle(isOn: $terms) { Text(.togglesAcceptTerms) }
          .toggleStyle(.dsCheckbox)
        Toggle(isOn: $newsletter) { Text(.togglesNewsletter) }
          .toggleStyle(.dsCheckbox)
      }

      ShowcaseGroup(title: .togglesGroupCheckboxDisabled) {
        Toggle(isOn: .constant(true)) { Text(.togglesOn) }
          .toggleStyle(.dsCheckbox)
          .disabled(true)
        Toggle(isOn: .constant(false)) { Text(.togglesOff) }
          .toggleStyle(.dsCheckbox)
          .disabled(true)
      }
    }
  }
}
