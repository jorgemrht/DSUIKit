import DSUIKit
import SwiftUI

struct FittedSheetShowcase: View {
  @State private var presentedSheet: FittedSheetSample?

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .showcaseExample) {
        ForEach(FittedSheetSample.allCases) { sample in
          Button(sample.name) {
            presentedSheet = sample
          }
          .buttonStyle(.dsSecondary)
          .buttonSizing(.flexible)
        }
      }
    }
    .sheet(item: $presentedSheet) { sample in
      switch sample {
      case .plain: PlainFittedSheet()
      case .titled: TitledFittedSheet()
      }
    }
  }
}

private enum FittedSheetSample: CaseIterable, Identifiable {
  case plain
  case titled

  var id: Self {
    self
  }

  var name: LocalizedStringResource {
    switch self {
    case .plain: .fittedSheetSamplePlain
    case .titled: .fittedSheetSampleTitled
    }
  }
}

private struct PlainFittedSheet: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    VStack(spacing: .spacingS) {
      Text(.fittedSheetTitle)
        .font(.title2.bold())
        .multilineTextAlignment(.center)
        .accessibilityAddTraits(.isHeader)
      FittedSheetRows()
      Button(.fittedSheetDone) { dismiss() }
        .buttonStyle(.dsPrimary)
        .buttonSizing(.flexible)
    }
    .padding(.spacingM)
    .dsFittedSheet()
  }
}

private struct TitledFittedSheet: View {
  @Environment(\.dismiss) private var dismiss

  var body: some View {
    NavigationStack {
      FittedSheetRows()
        .padding(.spacingM)
        .dsFittedSheet()
        .navigationTitle(Text(.fittedSheetTitle))
        .toolbarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) { dismiss() }
          }
        }
    }
  }
}

private struct FittedSheetRows: View {
  @State private var rows = 2

  var body: some View {
    VStack(spacing: .spacingS) {
      ForEach(0 ..< rows, id: \.self) { index in
        Text(.screenScrollRow(number: index + 1))
          .frame(maxWidth: .infinity, alignment: .leading)
          .dsCard()
      }
      ShowcaseRow {
        Button(.screenScrollFewer) {
          rows = max(1, rows - 1)
        }
        .buttonStyle(.dsSecondary)
        Button(.screenScrollMore) {
          rows = min(30, rows + 1)
        }
        .buttonStyle(.dsSecondary)
      }
    }
  }
}
