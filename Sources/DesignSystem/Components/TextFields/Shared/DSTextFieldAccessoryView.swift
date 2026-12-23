import SwiftUI

struct DSTextFieldAccessoryView: View {
  let accessory: DSTextFieldAccessory
  let appearance: DSTextFieldAppearance
  @FocusState.Binding var isFieldFocused: Bool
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
      iconButton(title, systemSymbol: systemSymbol) {
        action()
        #if os(tvOS)
        isFieldFocused = true
        #endif
      }
      .foregroundStyle(appearance.accessoryColor(isEnabled: isEnabled))
      .opacity(showsButton ? 1 : 0)
      .disabled(!showsButton)
      .accessibilityHidden(!showsButton)

    case let .systemSymbol(systemSymbol):
      Image(systemSymbol: systemSymbol)
        .foregroundStyle(appearance.accessoryColor(isEnabled: isEnabled))
        .accessibilityHidden(true)

    case let .button(title, systemSymbol, action):
      iconButton(title, systemSymbol: systemSymbol, action: action)
        .foregroundStyle(appearance.accessoryColor(isEnabled: isEnabled))

    case let .text(text):
      Text(text)
        .font(.body)
        .foregroundStyle(appearance.accessoryColor(isEnabled: isEnabled))
    }
  }

  private func iconButton(
    _ title: LocalizedStringResource,
    systemSymbol: DSSystemSymbol,
    action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      Label {
        Text(title)
      } icon: {
        Image(systemSymbol: systemSymbol)
      }
      .labelStyle(.iconOnly)
      .frame(minWidth: .controlSizeS, minHeight: .controlSizeS)
      .modifier(DSRequestedBorder())
      .contentShape(.rect)
    }
    #if os(tvOS)
    .buttonStyle(.borderless)
    #else
    .buttonStyle(.plain)
    #endif
    #if os(iOS) || os(macOS)
    .padding(.vertical, -Self.hitRegionOverflow)
    .padding(.trailing, -Self.hitRegionOverflow)
    #endif
  }

  #if os(iOS) || os(macOS)
  private static let hitRegionOverflow = (CGFloat.controlSizeS - .iconSizeM) / 2
  #endif
}
