import SwiftUI

public extension View {
  func dsFittedSheet() -> some View {
    modifier(DSFittedSheetModifier())
  }
}

private struct DSFittedSheetModifier: ViewModifier {
  @State private var fit = DSSheetFit()

  func body(content: Content) -> some View {
    ScrollView {
      content
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { fit.measure(content: $0) }
    }
    .scrollBounceBehavior(.basedOnSize)
    .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: { fit.measure(bar: $0) }
    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { _ in fit.settle() }
    .presentationDetents(fit.detents, selection: $fit.selection)
    #if os(macOS)
    .presentationSizing(.form.fitted(horizontal: false, vertical: true))
    #else
    .presentationSizing(DSFittedSheetSizing(height: fit.height))
    #endif
  }
}

#if !os(macOS)
private nonisolated struct DSFittedSheetSizing: PresentationSizing {
  let height: CGFloat?

  func proposedSize(for root: PresentationSizingRoot, context: PresentationSizingContext) -> ProposedViewSize {
    let form = FormPresentationSizing.form.proposedSize(for: root, context: context)
    return ProposedViewSize(width: form.width, height: height ?? form.height)
  }
}
#endif

nonisolated struct DSSheetFit: Equatable {
  var selection = PresentationDetent.medium
  private(set) var detents: Set<PresentationDetent> = [.medium]
  private var contentHeight: CGFloat = 0
  private var barHeight: CGFloat = 0

  var height: CGFloat? {
    contentHeight > 0 ? contentHeight + barHeight : nil
  }

  mutating func measure(content height: CGFloat) {
    let isFirst = contentHeight == 0
    contentHeight = height
    select()
    if isFirst { settle() }
  }

  mutating func measure(bar height: CGFloat) {
    barHeight = height
    select()
  }

  mutating func settle() {
    detents = [fitted]
  }

  private var fitted: PresentationDetent {
    height.map { .height($0) } ?? .medium
  }

  private mutating func select() {
    detents.insert(fitted)
    selection = fitted
  }
}

#if DEBUG
#Preview("Short content") {
  @Previewable @State var isPresented = true

  DSThemePreview {
    Button { isPresented = true } label: { Text(verbatim: "Open") }
      .buttonStyle(.dsSecondary)
      .sheet(isPresented: $isPresented) {
        VStack(spacing: .spacingS) {
          Text(verbatim: "Delete the draft?")
            .font(.title2.bold())
          Text(verbatim: "The sheet is as tall as its content.")
            .foregroundStyle(.dsLabel.secondary)
          Button {} label: { Text(verbatim: "Continue") }
            .buttonStyle(.dsPrimary)
        }
        .padding(.spacingM)
        .dsFittedSheet()
      }
  }
}

#Preview("Long content") {
  @Previewable @State var isPresented = true

  DSThemePreview {
    Button { isPresented = true } label: { Text(verbatim: "Open") }
      .buttonStyle(.dsSecondary)
      .sheet(isPresented: $isPresented) {
        VStack(spacing: .spacingS) {
          ForEach(0 ..< 30, id: \.self) { index in
            Text(verbatim: "Row \(index + 1)")
              .frame(maxWidth: .infinity, alignment: .leading)
              .dsCard()
          }
        }
        .padding(.spacingM)
        .dsFittedSheet()
      }
  }
}
#endif
