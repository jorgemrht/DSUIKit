import dsUIkit
import SwiftUI

struct ThemeValuesList: View {
  @Environment(\.dsTheme) private var theme

  var body: some View {
    ForEach(ThemeValueSample.allCases) { value in
      ShowcaseCodeRow(code: value.code) {
        ShowcaseSwatch(style: value.style(in: theme.colors))
      }
    }
  }
}
