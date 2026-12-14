import SwiftUI

public extension View {
  func dsAppUpdate(
    _ appUpdate: DSAppUpdate?,
    texts: DSAppUpdateTexts,
    systemSymbol: DSSystemSymbol,
    onUpdate: @escaping @MainActor () -> Void,
    onDismiss: @escaping @MainActor () -> Void
  ) -> some View {
    modifier(
      DSAppUpdateModifier(
        appUpdate: appUpdate,
        texts: texts,
        systemSymbol: systemSymbol,
        onUpdate: onUpdate,
        onDismiss: onDismiss
      )
    )
  }
}

private struct DSAppUpdateModifier: ViewModifier {
  let appUpdate: DSAppUpdate?
  let texts: DSAppUpdateTexts
  let systemSymbol: DSSystemSymbol
  let onUpdate: @MainActor () -> Void
  let onDismiss: @MainActor () -> Void

  func body(content: Content) -> some View {
    #if os(macOS)
    content.sheet(item: presented) { presented in
      updateView(presented.appUpdate)
        .presentationSizing(.form)
    }
    #else
    content.fullScreenCover(item: presented) { presented in
      updateView(presented.appUpdate)
    }
    #endif
  }

  private var presented: Binding<DSPresentedAppUpdate?> {
    Binding {
      appUpdate.map(DSPresentedAppUpdate.init)
    } set: { newValue in
      if newValue == nil, appUpdate != nil {
        onDismiss()
      }
    }
  }

  private func updateView(_ appUpdate: DSAppUpdate) -> some View {
    DSAppUpdateView(
      appUpdate: appUpdate,
      texts: texts,
      systemSymbol: systemSymbol,
      onUpdate: onUpdate,
      onDismiss: onDismiss
    )
    .interactiveDismissDisabled(appUpdate.isRequired)
  }
}

private struct DSPresentedAppUpdate: Identifiable {
  let id = 0
  let appUpdate: DSAppUpdate
}
