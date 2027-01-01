import DSUIKit
import SwiftUI

struct TextFieldsShowcase: View {
  @State private var plain = ""
  @State private var automatic = ShowcaseSample.email
  @State private var bordered = ""
  @State private var disabled = ""
  @State private var state = TextFieldStateOption.normal
  @State private var texts: [TextFieldSample: String] = [.clearAlways: ShowcaseSample.email]

  var body: some View {
    ShowcasePage {
      #if os(tvOS) || os(watchOS)
      ShowcaseCaption(.textFieldsVariantsAlike)
      #endif

      ShowcaseGroup(title: .textFieldsGroupPlain) {
        TextField(.textFieldsName, text: $plain)
          .dsTextField(.plain, title: .textFieldsName, message: .textFieldsHelperText)
      }

      ShowcaseGroup(title: .textFieldsGroupAutomatic) {
        TextField(.textFieldsEmail, text: $automatic)
          .dsTextField(
            .automatic,
            title: .textFieldsEmail,
            systemSymbol: .envelope,
            accessory: .clear(
              $automatic,
              title: .textFieldsClear,
              systemSymbol: .clearText
            )
          )
      }

      ShowcaseGroup(title: .textFieldsGroupBorderedError) {
        SecureField(.textFieldsPassword, text: $bordered)
          .dsTextField(
            .bordered,
            title: .textFieldsPassword,
            message: .textFieldsPasswordHint(count: SignUpModel.minimumPasswordLength),
            state: .error,
            errorAnnouncement: .textFieldsPasswordErrorAnnouncement
          )
      }

      ShowcaseGroup(title: .textFieldsGroupPlainDisabled) {
        TextField(.textFieldsUsername, text: $disabled)
          .dsTextField(.plain, title: .textFieldsUsername)
          .disabled(true)
      }

      variantsByState
      accessories
      #if os(macOS)
      cornerStyles
      #endif

      appearances

      #if !os(tvOS) && !os(watchOS)
      ShowcaseGroup(title: .textFieldsGroupInheritedVariant) {
        VStack(alignment: .leading, spacing: .spacingS) {
          TextField(.textFieldsName, text: text(.inheritedName))
            .dsTextField(title: .textFieldsName)
          TextField(.textFieldsEmail, text: text(.inheritedEmail))
            .dsTextField(title: .textFieldsEmail)
        }
        .dsTextFieldVariant(.bordered)
      }
      #endif
    }
  }

  @ViewBuilder
  private var appearances: some View {
    ShowcaseGroup(title: .textFieldsGroupAppearance) {
      TextField(.textFieldsPlaceholder, text: text(.appearance))
        .dsTextField(
          .bordered,
          title: .textFieldsTintedAppearance,
          appearance: .tinted(.dsSuccess)
        )
    }

    ShowcaseGroup(title: .textFieldsGroupCustomAppearance) {
      VStack(alignment: .leading, spacing: .spacingS) {
        TextField(.textFieldsPlaceholder, text: text(.customTinted))
          .dsTextField(
            .automatic,
            title: .textFieldsCustomTinted,
            message: .textFieldsHelperText,
            systemSymbol: .search,
            appearance: .showcaseCustom
          )
        TextField(.textFieldsPlaceholder, text: text(.customBordered))
          .dsTextField(.bordered, title: .textFieldsCustomBordered, appearance: .showcaseCustom)
        TextField(.textFieldsPlaceholder, text: text(.customError))
          .dsTextField(
            .bordered,
            title: .textFieldsCustomError,
            message: .textFieldsHelperText,
            state: .error,
            appearance: .showcaseCustom
          )
        TextField(.textFieldsPlaceholder, text: text(.customDisabled))
          .dsTextField(.bordered, title: .textFieldsCustomDisabled, appearance: .showcaseCustom)
          .disabled(true)
      }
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

      VStack(alignment: .leading, spacing: .spacingS) {
        ForEach(DSTextFieldVariant.samples, id: \.self) { variant in
          TextField(.textFieldsPlaceholder, text: text(.variant(variant)))
            .dsTextField(variant, title: variant.title, message: .textFieldsHelperText, state: state.state)
            .disabled(state == .disabled)
        }
      }
    }
  }

  private var accessories: some View {
    ShowcaseGroup(title: .textFieldsGroupAccessories) {
      VStack(alignment: .leading, spacing: .spacingS) {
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
  }

  #if os(macOS)
  private var cornerStyles: some View {
    ShowcaseGroup(title: .textFieldsGroupCornerStyle) {
      TextField(.textFieldsPlaceholder, text: text(.capsule))
        .dsTextField(.bordered, title: .textFieldsCornerCapsule, cornerStyle: .capsule)

      TextField(.textFieldsPlaceholder, text: text(.rounded))
        .dsTextField(.bordered, title: .textFieldsCornerRounded, cornerStyle: .fixed(.cornerRadiusM))
    }
  }
  #endif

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
  case rounded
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
  case error
  case disabled

  var id: Self {
    self
  }

  var title: LocalizedStringResource {
    switch self {
    case .normal: .textFieldsStateNormal
    case .error: .textFieldsStateError
    case .disabled: .textFieldsStateDisabled
    }
  }

  var state: DSTextFieldState {
    switch self {
    case .normal, .disabled: .normal
    case .error: .error
    }
  }
}

private extension DSTextFieldVariant {
  static var samples: [Self] {
    #if os(tvOS) || os(watchOS)
    [.automatic]
    #else
    allCases
    #endif
  }

  var title: LocalizedStringResource {
    switch self {
    case .automatic: .textFieldsVariantAutomatic
    case .plain: .textFieldsVariantPlain
    case .bordered: .textFieldsVariantBordered
    }
  }
}

extension DSTextFieldAppearance {
  static let showcaseCustom = DSTextFieldAppearance(
    text: .dsInfo.label,
    accessory: .dsInfo,
    placeholder: .dsLabel.tertiary,
    title: showcaseTitle,
    message: .dsLabel.secondary,
    error: .dsWarning,
    disabledContent: .dsLabel.quaternary,
    tint: .dsInfo
  )

  private static var showcaseTitle: some ShapeStyle {
    #if os(visionOS)
    .dsInfo.label
    #else
    .dsInfo
    #endif
  }
}

extension Dictionary where Value == String {
  subscript(text key: Key) -> String {
    get { self[key] ?? "" }
    set { self[key] = newValue }
  }
}
