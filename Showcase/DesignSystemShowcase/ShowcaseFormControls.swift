import DSUIKit
import Observation
import SwiftUI

enum PreferencesField: Hashable, CaseIterable {
  case country
  case birthday
}

enum PreferencesPlan: CaseIterable, Identifiable {
  case free
  case pro
  case team

  var id: Self {
    self
  }

  var title: LocalizedStringResource {
    switch self {
    case .free: .formControlsPlanFree
    case .pro: .formControlsPlanPro
    case .team: .formControlsPlanTeam
    }
  }
}

@Observable
@MainActor
final class PreferencesModel {
  static let countries = ["ES", "MX", "AR"]
  static let minimumAge = 18

  var country = ""
  var birthday = Calendar.current.date(byAdding: .year, value: -10, to: .now) ?? .now
  var plan = PreferencesPlan.free
  var validation = DSFormValidation<PreferencesField>()

  let countryRule = DSValidation<String> { $0.isEmpty ? .invalid(.formControlsChooseCountry) : .valid }

  let birthdayRule = DSValidation<Date> { birthday in
    let years = Calendar.current.dateComponents([.year], from: birthday, to: .now).year ?? 0
    return years >= PreferencesModel.minimumAge
      ? .valid
      : .invalid(.formControlsMinimumAge(age: PreferencesModel.minimumAge))
  }

  func submit() {
    validation.validate(.country, value: country, using: countryRule)
    validation.validate(.birthday, value: birthday, using: birthdayRule)
  }
}

struct FormControlsShowcase: View {
  @State private var model = PreferencesModel()
  @Environment(\.locale) private var locale

  var body: some View {
    @Bindable var model = model

    Form {
      Section {
        ShowcaseMenuPicker(title: .formControlsCountry, selection: $model.country) {
          Text(.formControlsSelect).tag("")
          ForEach(PreferencesModel.countries, id: \.self) { country in
            Text(locale.localizedString(forRegionCode: country) ?? country).tag(country)
          }
        }
        .dsFieldMessage(model.validation[.country])
        .dsValidated(PreferencesField.country, value: model.country, validator: model.countryRule)

        #if !os(tvOS) && !os(watchOS)
        DatePicker(
          .formControlsBirthday,
          selection: $model.birthday,
          in: ...Date.now,
          displayedComponents: .date
        )
        .dsFieldMessage(model.validation[.birthday], appearance: .showcaseCustom)
        .dsValidated(PreferencesField.birthday, value: model.birthday, validator: model.birthdayRule)
        #endif
      } header: {
        Text(.formControlsSectionPickers)
      } footer: {
        Text(.formControlsErrorsHint)
      }

      #if os(iOS)
      Section {
        Picker(.formControlsPlan, selection: $model.plan) {
          ForEach(PreferencesPlan.allCases) { plan in
            Text(plan.title).tag(plan)
          }
        }
        .pickerStyle(.wheel)
      } header: {
        Text(.formControlsSectionWheelPicker)
      }
      #endif

      Section {
        LabeledContent(.formControlsPlan) {
          Text(model.plan.title)
        }

        LabeledContent(.formControlsNotifications) {
          Text(.formControlsNotificationsOn)
        }

        LabeledContent(.formControlsSync) {
          Text(.formControlsSyncUnavailable)
        }
        .disabled(true)
      } header: {
        Text(.formControlsSectionRows)
      }

      Section {
        Button(.formControlsDeleteAccount, role: .destructive) {}
          #if !os(tvOS)
          .buttonStyle(.dsTertiary)
          #endif
      }

      ShowcaseFormAction(title: .formControlsCheck, action: model.submit)
    }
    .formStyle(.ds)
    .showcasePrimaryAction(.formControlsCheck, action: model.submit)
    .dsForm(validation: $model.validation)
  }
}

struct ShowcaseMenuPicker<Value: Hashable, Options: View>: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let title: LocalizedStringResource
  @Binding var selection: Value
  @ViewBuilder let options: Options

  var body: some View {
    #if os(watchOS)
    Picker(title, selection: $selection) {
      options
    }
    .pickerStyle(.navigationLink)
    #else
    if dynamicTypeSize.isAccessibilitySize {
      VStack(alignment: .leading, spacing: .spacingXXS) {
        Text(title)
          .accessibilityHidden(true)
        picker
      }
    } else {
      LabeledContent {
        picker
      } label: {
        Text(title)
      }
      #if os(tvOS)
      .focusSection()
      #endif
    }
    #endif
  }

  #if !os(watchOS)
  private var picker: some View {
    Picker(title, selection: $selection) {
      options
    }
    .pickerStyle(.menu)
    .labelsHidden()
  }
  #endif
}
