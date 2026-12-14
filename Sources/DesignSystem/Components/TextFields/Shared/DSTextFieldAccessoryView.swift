import SwiftUI

struct DSTextFieldAccessoryView: View {
  let accessory: DSTextFieldAccessory
  let appearance: DSTextFieldAppearance
  let isFocused: Bool

  @Environment(\.isEnabled) private var isEnabled

  var body: some View {
    switch accessory {
    case let .clearButton(title, systemSymbol, isVisible, whileEditing, action):
      let showsButton = DSTextFieldAccessory.showsClearButton(
        isVisible: isVisible,
        whileEditing: whileEditing,
        isFocused: isFocused
      )
      Button(title, systemImage: systemSymbol.rawValue) {
        action()
      }
      .labelStyle(.iconOnly)
      .buttonStyle(.plain)
      .frame(minWidth: .controlSizeS, minHeight: .controlSizeS)
      .foregroundStyle(appearance.accessoryColor(isEnabled: isEnabled))
      .opacity(showsButton ? 1 : 0)
      .disabled(!showsButton)
      .accessibilityHidden(!showsButton)

    case let .systemSymbol(systemSymbol):
      Image(systemSymbol: systemSymbol)
        .foregroundStyle(appearance.accessoryColor(isEnabled: isEnabled))
        .accessibilityHidden(true)

    case let .button(title, systemSymbol, action):
      Button(title, systemImage: systemSymbol.rawValue, action: action)
        .labelStyle(.iconOnly)
        .buttonStyle(.plain)
        .frame(minWidth: .controlSizeS, minHeight: .controlSizeS)
        .foregroundStyle(appearance.accessoryColor(isEnabled: isEnabled))

    case let .text(text):
      Text(text)
        .font(.body)
        .foregroundStyle(appearance.accessoryColor(isEnabled: isEnabled))
    }
  }
}
