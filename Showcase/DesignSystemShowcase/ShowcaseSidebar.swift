import dsUIkit
import SwiftUI

struct ShowcaseSidebar: View {
  @Binding var appearance: ShowcaseAppearance
  @Binding var theme: ShowcaseTheme
  @Binding var language: ShowcaseLanguage
  @Binding var selection: ShowcaseSection?

  var body: some View {
    List(selection: $selection) {
      Section {
        Picker(.rootAppearanceTitle, selection: $appearance) {
          ForEach(ShowcaseAppearance.allCases) { appearance in
            Text(appearance.title).tag(appearance)
          }
        }
        .showcaseSegmentedPicker()

        Picker(.rootThemeTitle, selection: $theme) {
          ForEach(ShowcaseTheme.allCases) { theme in
            Text(theme.title).tag(theme)
          }
        }
        .showcaseSegmentedPicker()

        Picker(.rootLanguageTitle, selection: $language) {
          ForEach(ShowcaseLanguage.allCases) { language in
            Text(language.title).tag(language)
          }
        }
        .showcaseSegmentedPicker()
      }
      .showcaseRowBackground()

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
      .showcaseRowBackground()
    }
    .foregroundStyle(.dsLabel)
    .dsListBackgroundColor(.dsGroupedBackground)
    .navigationTitle(Text(verbatim: "dsUIkit"))
  }
}
