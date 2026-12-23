import SwiftUI

public enum DSTextFieldAccessory {
  case clearButton(
    title: LocalizedStringResource,
    systemSymbol: DSSystemSymbol,
    isVisible: Bool,
    whileEditing: Bool = true,
    action: () -> Void
  )
  case systemSymbol(DSSystemSymbol)
  case button(title: LocalizedStringResource, systemSymbol: DSSystemSymbol, action: () -> Void)
  case text(LocalizedStringResource)

  public static func clear(
    _ text: Binding<String>,
    title: LocalizedStringResource,
    systemSymbol: DSSystemSymbol,
    whileEditing: Bool = true
  ) -> Self {
    .clearButton(
      title: title,
      systemSymbol: systemSymbol,
      isVisible: !text.wrappedValue.isEmpty,
      whileEditing: whileEditing
    ) {
      text.wrappedValue = ""
    }
  }

  static func showsLeadingSymbol(beside accessory: Self?) -> Bool {
    #if os(watchOS)
    switch accessory {
    case .button, .clearButton: false
    case .systemSymbol, .text, nil: true
    }
    #else
    true
    #endif
  }

  static func showsClearButton(isVisible: Bool, whileEditing: Bool, isFocused: Bool) -> Bool {
    #if os(tvOS) || os(watchOS)
    isVisible
    #else
    isVisible && (isFocused || !whileEditing)
    #endif
  }
}
