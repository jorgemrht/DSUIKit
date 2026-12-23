import DSUIKit
import SwiftUI

struct ShowcaseSidebar: View {
  @Binding var appearance: ShowcaseAppearance
  @Binding var theme: ShowcaseTheme
  @Binding var language: ShowcaseLanguage
  @Binding var selection: ShowcaseSection?
  let fillsRows: Bool

  var body: some View {
    List(selection: $selection) {
      Section {
        ShowcaseSetting(title: .rootAppearanceTitle, selection: $appearance, name: \.title)
        ShowcaseSetting(title: .rootThemeTitle, selection: $theme, name: \.title)
        ShowcaseSetting(title: .rootLanguageTitle, selection: $language, name: \.title)
      }
      .showcaseRowBackground(isVisible: fillsRows)

      Section {
        ForEach(ShowcaseSection.allCases) { section in
          NavigationLink(value: section) {
            Text(section.title)
          }
        }
      } header: {
        Text(.rootComponents)
          .foregroundStyle(.dsLabel.secondary)
      }
      .showcaseRowBackground(isVisible: fillsRows)
    }
    .foregroundStyle(.dsLabel)
    #if !os(tvOS)
    .dsListBackgroundColor(.dsGroupedBackground)
    #endif
    .navigationTitle(Text(.rootLibraryName))
    #if os(macOS)
    .navigationSplitViewColumnWidth(min: 220, ideal: 240)
    #endif
  }
}

private struct ShowcaseSetting<Value: CaseIterable & Hashable & Identifiable>: View where Value.AllCases == [Value] {
  let title: LocalizedStringResource
  @Binding var selection: Value
  let name: KeyPath<Value, LocalizedStringResource>

  var body: some View {
    #if os(tvOS)
    Button {
      let values = Value.allCases
      let next = values.firstIndex(of: selection).map { ($0 + 1) % values.count } ?? 0
      selection = values[next]
    } label: {
      VStack(alignment: .leading) {
        Text(title)
        ShowcaseSettingValue(name: selection[keyPath: name])
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    #else
    Picker(title, selection: $selection) {
      ForEach(Value.allCases) { value in
        Text(value[keyPath: name]).tag(value)
      }
    }
    .showcaseSidebarPicker()
    #endif
  }
}

#if os(tvOS)
private struct ShowcaseSettingValue: View {
  @Environment(\.isFocused) private var isFocused

  let name: LocalizedStringResource

  var body: some View {
    Text(name)
      .font(.caption)
      .foregroundStyle(isFocused ? AnyShapeStyle(.secondary) : AnyShapeStyle(.dsLabel.secondary))
  }
}
#endif
