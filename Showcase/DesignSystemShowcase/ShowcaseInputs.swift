import dsUIkit
import SwiftUI

struct TextFieldsShowcase: View {
  @State private var plain = ""
  @State private var tinted = ShowcaseSample.email
  @State private var bordered = ""
  @State private var underlined = ""
  @State private var state = TextFieldStateOption.normal
  @State private var texts: [TextFieldSample: String] = [.clearAlways: ShowcaseSample.email]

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
            state: .error,
            errorAnnouncement: .textFieldsPasswordErrorAnnouncement
          )
      }

      ShowcaseGroup(title: .textFieldsGroupUnderlinedDisabled) {
        TextField(.textFieldsUsername, text: $underlined)
          .dsTextField(.underlined, title: .textFieldsUsername)
          .disabled(true)
      }

      variantsByState
      accessories
      cornerStyles

      appearances

      ShowcaseGroup(title: .textFieldsGroupInheritedVariant) {
        VStack(alignment: .leading, spacing: .spacingS) {
          TextField(.textFieldsName, text: text(.inheritedName))
            .dsTextField(title: .textFieldsName)
          TextField(.textFieldsEmail, text: text(.inheritedEmail))
            .dsTextField(title: .textFieldsEmail)
        }
        .dsTextFieldVariant(.underlined)
      }
    }
  }

  @ViewBuilder
  private var appearances: some View {
    ShowcaseGroup(title: .textFieldsGroupAppearance) {
      TextField(.textFieldsPlaceholder, text: text(.appearance))
        .dsTextField(
          .bordered,
          title: .textFieldsTintedAppearance,
          state: .focused,
          appearance: .tinted(.dsSecondaryAccent)
        )
    }

    ShowcaseGroup(title: .textFieldsGroupCustomAppearance) {
      TextField(.textFieldsPlaceholder, text: text(.customTinted))
        .dsTextField(
          .tinted,
          title: .textFieldsCustomTinted,
          message: .textFieldsHelperText,
          systemSymbol: .search,
          appearance: .showcaseCustom
        )
      TextField(.textFieldsPlaceholder, text: text(.customBordered))
        .dsTextField(.bordered, title: .textFieldsCustomFocused, state: .focused, appearance: .showcaseCustom)
      TextField(.textFieldsPlaceholder, text: text(.customError))
        .dsTextField(
          .bordered,
          title: .textFieldsCustomError,
          message: .textFieldsHelperText,
          state: .error,
          appearance: .showcaseCustom
        )
      TextField(.textFieldsPlaceholder, text: text(.customDisabled))
        .dsTextField(.tinted, title: .textFieldsCustomDisabled, appearance: .showcaseCustom)
        .disabled(true)
    }
  }

  private var variantsByState: some View {
    ShowcaseGroup(title: .textFieldsGroupVariants) {
      Picker(.textFieldsStateTitle, selection: $state) {
        ForEach(TextFieldStateOption.allCases) { option in
          Text(option.title).tag(option)
        }
      }
      .showcaseSegmentedPicker()

      ForEach(DSTextFieldVariant.allCases, id: \.self) { variant in
        TextField(.textFieldsPlaceholder, text: text(.variant(variant)))
          .dsTextField(variant, title: variant.title, message: .textFieldsHelperText, state: state.state)
          .disabled(state == .disabled)
      }
    }
  }

  private var accessories: some View {
    ShowcaseGroup(title: .textFieldsGroupAccessories) {
      TextField(.textFieldsPlaceholder, text: text(.symbolAccessory))
        .dsTextField(.bordered, title: .textFieldsAccessorySymbol, accessory: .systemSymbol(.checkmark))

      TextField(.textFieldsPlaceholder, text: text(.buttonAccessory))
        .dsTextField(
          .bordered,
          title: .textFieldsAccessoryButton,
          accessory: .button(title: .textFieldsSearch, systemSymbol: .search) {}
        )

      TextField(.textFieldsPlaceholder, text: text(.textAccessory))
        .dsTextField(.bordered, title: .textFieldsAccessoryText, accessory: .text(.textFieldsDomainSuffix))

      TextField(.textFieldsPlaceholder, text: text(.clearAlways))
        .dsTextField(
          .bordered,
          title: .textFieldsAccessoryClearAlways,
          accessory: .clearButton(
            title: .textFieldsClear,
            systemSymbol: .clearText,
            isVisible: !texts[text: .clearAlways].isEmpty,
            whileEditing: false
          ) {
            texts[.clearAlways] = ""
          }
        )
    }
  }

  private var cornerStyles: some View {
    ShowcaseGroup(title: .textFieldsGroupCornerStyle) {
      TextField(.textFieldsPlaceholder, text: text(.capsule))
        .dsTextField(.tinted, title: .textFieldsCornerCapsule, cornerStyle: .capsule)

      TextField(.textFieldsPlaceholder, text: text(.fixed))
        .dsTextField(.bordered, title: .textFieldsCornerFixed, cornerStyle: .fixed(.cornerRadiusXS))

      TextField(.textFieldsPlaceholder, text: text(.concentric))
        .dsTextField(.bordered, title: .textFieldsCornerConcentric, cornerStyle: .concentric())
        .showcaseConcentricContainer()
    }
  }

  private func text(_ sample: TextFieldSample) -> Binding<String> {
    $texts[text: sample]
  }
}

private enum TextFieldSample: Hashable {
  case variant(DSTextFieldVariant)
  case symbolAccessory
  case buttonAccessory
  case textAccessory
  case clearAlways
  case capsule
  case fixed
  case concentric
  case appearance
  case customTinted
  case customBordered
  case customError
  case customDisabled
  case inheritedName
  case inheritedEmail
}

private enum TextFieldStateOption: CaseIterable, Identifiable {
  case normal
  case focused
  case error
  case disabled

  var id: Self {
    self
  }

  var title: LocalizedStringResource {
    switch self {
    case .normal: .textFieldsStateNormal
    case .focused: .textFieldsStateFocused
    case .error: .textFieldsStateError
    case .disabled: .textFieldsStateDisabled
    }
  }

  var state: DSTextFieldState {
    switch self {
    case .normal, .disabled: .normal
    case .focused: .focused
    case .error: .error
    }
  }
}

private extension DSTextFieldVariant {
  var title: LocalizedStringResource {
    switch self {
    case .plain: .textFieldsVariantPlain
    case .tinted: .textFieldsVariantTinted
    case .bordered: .textFieldsVariantBordered
    case .underlined: .textFieldsVariantUnderlined
    }
  }
}

extension DSTextFieldAppearance {
  static let showcaseCustom = DSTextFieldAppearance(
    text: .dsInfo.label,
    accessory: .dsInfo,
    placeholder: .dsLabel.tertiary,
    label: .dsInfo,
    helper: .dsLabel.secondary,
    container: .dsInfo.background,
    borderedContainer: .dsBackground,
    indicator: .dsInfo,
    focusedIndicator: .dsTertiaryAccent,
    error: .dsWarning,
    disabledContent: .dsLabel.quaternary,
    disabledContainer: .dsFill.secondary,
    disabledTintedIndicator: .dsInfo.background,
    disabledBorderedIndicator: .dsInfo.background
  )
}

extension Dictionary where Value == String {
  subscript(text key: Key) -> String {
    get { self[key] ?? "" }
    set { self[key] = newValue }
  }
}
