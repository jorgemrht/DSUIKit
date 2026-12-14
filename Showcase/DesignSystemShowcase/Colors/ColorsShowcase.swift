import dsUIkit
import SwiftUI

struct ColorsShowcase: View {
  @Environment(\.showcaseTheme) private var theme

  var body: some View {
    ShowcasePage {
      VStack(alignment: .leading, spacing: .spacingXXXS) {
        Text(.colorsRoleCount(count: ColorRoleGroup.roleCount))
          .font(.headline)
        Text(.colorsLibraryCount(count: ColorRoleGroup.libraryCount))
        Text(.colorsUnusedCount(count: ColorRoleGroup.unusedCount))
      }
      .foregroundStyle(.dsLabel.secondary)

      ForEach(ColorRoleGroup.all) { group in
        ShowcaseGroup(title: group.title) {
          ForEach(group.roles) { role in
            ColorRoleRow(role: role, theme: theme)
          }
        }
      }
    }
  }
}
