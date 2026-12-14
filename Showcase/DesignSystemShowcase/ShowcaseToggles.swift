import dsUIkit
import SwiftUI

struct TogglesShowcase: View {
  @State private var notifications = true
  @State private var airplane = false
  @State private var terms = true
  @State private var newsletter = false
  @State private var tintedSwitch = true
  @State private var tintedCheckbox = true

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

      ShowcaseGroup(title: .togglesGroupTint) {
        Toggle(isOn: $tintedSwitch) { Text(.togglesTintedSwitch) }
          .toggleStyle(.dsSwitch(tint: .dsSuccess))
        Toggle(isOn: $tintedCheckbox) { Text(.togglesTintedCheckbox) }
          .toggleStyle(.dsCheckbox(tint: .dsSuccess))
      }
    }
  }
}
