import SwiftUI

struct DSReportsInvalidField<Field: Hashable & CaseIterable>: ViewModifier {
  @Environment(\.locale) private var locale

  let form: DSResolvedForm<Field>

  func body(content: Content) -> some View {
    #if os(watchOS)
    ScrollViewReader { proxy in
      reporting(content) { field in
        proxy.scrollTo(DSScrollTarget(field: field), anchor: .center)
      }
    }
    #else
    reporting(content) { _ in }
    #endif
  }

  private func reporting(_ content: Content, onInvalid: @escaping (Field) -> Void) -> some View {
    content.onChange(of: form.validation.wrappedValue.requests.identifiers) { previous, _ in
      let validation = form.validation.wrappedValue
      if let field = validation.invalidField(requestedSince: previous, in: form.order) {
        onInvalid(field)
        validation[field]?.message?.announce(in: locale, priority: .high)
      }
    }
  }
}

#if os(watchOS)
private struct DSScrollTarget<Field: Hashable>: Hashable {
  let field: Field
}
#endif

extension View {
  func dsScrollTarget(_ field: some Hashable) -> some View {
    #if os(watchOS)
    id(DSScrollTarget(field: field))
    #else
    self
    #endif
  }
}
