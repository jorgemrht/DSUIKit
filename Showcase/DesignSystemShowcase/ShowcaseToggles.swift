import DSUIKit
import SwiftUI

struct TogglesShowcase: View {
  @State private var notifications = true
  @State private var airplane = false
  @State private var terms = true
  @State private var newsletter = false
  @State private var channels = [NotificationChannel(title: .togglesEmail, isOn: true), .init(title: .togglesMessages)]
  @State private var disabledChannels = [true, false]
  @State private var tintedSwitch = true
  @State private var tintedCheckbox = true
  @State private var isMoved = false

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .togglesGroupSwitch) {
        ShowcaseCaption(.togglesSwitchCaption)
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

      ShowcaseGroup(title: .togglesGroupCheckboxMixed) {
        ShowcaseCaption(.togglesMixedCaption)
        Toggle(sources: $channels, isOn: \.isOn) { Text(.togglesAllChannels) }
          .toggleStyle(.dsCheckbox)
        ForEach($channels) { $channel in
          Toggle(isOn: $channel.isOn) { Text(channel.title) }
            .toggleStyle(.dsCheckbox)
        }
        .padding(.leading, .spacingM)
      }

      ShowcaseGroup(title: .togglesGroupCheckboxDisabled) {
        Toggle(isOn: .constant(true)) { Text(.togglesOn) }
          .toggleStyle(.dsCheckbox)
          .disabled(true)
        Toggle(isOn: .constant(false)) { Text(.togglesOff) }
          .toggleStyle(.dsCheckbox)
          .disabled(true)
        Toggle(sources: $disabledChannels, isOn: \.self) { Text(.togglesMixed) }
          .toggleStyle(.dsCheckbox)
          .disabled(true)
      }

      ShowcaseGroup(title: .togglesGroupTint) {
        Toggle(isOn: $tintedSwitch) { Text(.togglesTintedSwitch) }
          .toggleStyle(.dsSwitch(tint: .dsInfo))
        Toggle(isOn: $tintedCheckbox) { Text(.togglesTintedCheckbox) }
          .toggleStyle(.dsCheckbox(tint: .dsSuccess))
      }

      ShowcaseGroup(title: .togglesGroupAnimation) {
        ShowcaseCaption(.togglesAnimationCaption)
        Toggle(isOn: $isMoved) { Text(.togglesMove) }
          .toggleStyle(.dsSwitch)
        Capsule()
          .fill(.dsAccent)
          .frame(width: .controlSizeS, height: .spacingS)
          .frame(maxWidth: .infinity, alignment: isMoved ? .trailing : .leading)
          .dsAnimation(.snappy, value: isMoved)
          .accessibilityHidden(true)
        Circle()
          .fill(.dsAccent)
          .frame(width: .controlSizeS, height: .controlSizeS)
          .opacity(isMoved ? 1 : .opacityDisabledControl)
          .dsAnimation(.smooth, reduced: .easeInOut, value: isMoved)
          .accessibilityHidden(true)
      }
    }
  }
}

private struct NotificationChannel: Identifiable {
  let id = UUID()
  let title: LocalizedStringResource
  var isOn = false
}
