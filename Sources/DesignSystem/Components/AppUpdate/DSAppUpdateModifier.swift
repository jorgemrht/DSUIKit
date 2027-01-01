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

  @State private var presentationID = 0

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
      appUpdate.map { DSPresentedAppUpdate(id: presentationID, appUpdate: $0) }
    } set: { newValue in
      guard newValue == nil, let appUpdate else { return }
      if appUpdate.isRequired {
        presentationID += 1
      } else {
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
    #if os(tvOS)
    .onKeyPress(.escape) {
      appUpdate.isRequired ? .handled : .ignored
    }
    #elseif os(watchOS)
    .toolbarVisibility(appUpdate.isRequired ? .hidden : .automatic, for: .navigationBar)
    #endif
  }
}

private struct DSPresentedAppUpdate: Identifiable {
  let id: Int
  let appUpdate: DSAppUpdate
}
