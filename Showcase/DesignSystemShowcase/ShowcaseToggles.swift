import dsUIkit
import SwiftUI

struct TogglesShowcase: View {
  @State private var notifications = true
  @State private var airplane = false
  @State private var terms = true
  @State private var newsletter = false
  @State private var tintedSwitch = true
  @State private var tintedCheckbox = true
  @State private var customSwitch = false
  @State private var customCheckbox = true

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

      ShowcaseGroup(title: .togglesGroupTintedAppearance) {
        Toggle(isOn: $tintedSwitch) { Text(.togglesTintedSwitch) }
          .toggleStyle(.dsSwitch(appearance: .tinted(.dsSuccess)))
        Toggle(isOn: $tintedCheckbox) { Text(.togglesTintedCheckbox) }
          .toggleStyle(.dsCheckbox(appearance: .tinted(.dsSuccess)))
      }

      ShowcaseGroup(title: .togglesGroupCustomAppearance) {
        Toggle(isOn: $customSwitch) { Text(.togglesCustomSwitch) }
          .toggleStyle(.dsSwitch(appearance: .showcaseCustom))
        Toggle(isOn: $customCheckbox) { Text(.togglesCustomCheckbox) }
          .toggleStyle(.dsCheckbox(appearance: .showcaseCustom))
        Toggle(isOn: .constant(true)) { Text(.togglesOn) }
          .toggleStyle(.dsSwitch(appearance: .showcaseCustom))
          .disabled(true)
        Toggle(isOn: .constant(false)) { Text(.togglesOff) }
          .toggleStyle(.dsCheckbox(appearance: .showcaseCustom))
          .disabled(true)
      }
    }
  }
}

private extension DSToggleAppearance {
  static let showcaseCustom = DSToggleAppearance(
    onTrack: .dsTertiaryAccent,
    onThumb: .dsTertiaryAccent.prominentLabel,
    offTrack: .dsFill,
    offThumb: .dsBackground,
    offBorder: .dsSeparator.opaque,
    label: .dsTertiaryAccent.label,
    disabledOnTrack: Color.dsTertiaryAccentBackground,
    disabledOnThumb: Color.dsTertiaryAccentProminentLabel,
    disabledOffTrack: Color.dsGroupedBackground,
    disabledOffThumb: Color.dsGroupedBackgroundSecondary,
    disabledOffBorder: Color.dsSeparatorOpaque,
    disabledLabel: .dsLabel.tertiary,
    checkmark: .dsTertiaryAccent.prominentLabel,
    disabledCheckmark: Color.dsTertiaryAccentLabel
  )
}
