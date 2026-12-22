import DSUIKit
import SwiftUI

struct IconAndFABShowcase: View {
  var body: some View {
    ShowcasePage {
      iconButtons
      fabs
    }
  }

  @ViewBuilder
  private var iconButtons: some View {
    ShowcaseGroup(title: .iconButtonsGroupIconButton) {
      ShowcaseOptions {
        ForEach(DSButtonHierarchy.allCases, id: \.self) { hierarchy in
          ShowcaseOption(title: hierarchy.title) {
            DSIconButton(.iconButtonsSearch, systemSymbol: .search, hierarchy: hierarchy) {}
          }
        }
        ShowcaseOption(title: .optionDisabled) {
          DSIconButton(.iconButtonsSearch, systemSymbol: .search) {}.disabled(true)
        }
      }
    }

    ShowcaseGroup(title: .iconButtonsGroupDestructiveRole) {
      ShowcaseOptions {
        ForEach(DSButtonHierarchy.allCases, id: \.self) { hierarchy in
          ShowcaseOption(title: hierarchy.title) {
            DSIconButton(.iconButtonsDelete, systemSymbol: .trash, hierarchy: hierarchy, role: .destructive) {}
          }
        }
      }
    }

    ShowcaseGroup(title: .iconButtonsGroupTint) {
      Button(.iconButtonsFavorite, systemSymbol: .heart) {}
        .buttonStyle(.dsIcon(hierarchy: .secondary, tint: .dsWarning))
    }

    ShowcaseGroup(title: .iconButtonsGroupIconButtonControlSize) {
      ShowcaseOptions {
        ForEach(ShowcaseControlSize.allCases) { size in
          ShowcaseOption(title: size.title) {
            Button(role: .close) {}
              .buttonStyle(.dsIcon(hierarchy: .secondary))
              .controlSize(size.controlSize)
          }
        }
      }
    }
  }

  @ViewBuilder
  private var fabs: some View {
    ShowcaseGroup(title: .iconButtonsGroupFab) {
      ShowcaseOptions {
        ForEach(ShowcaseFABTint.allCases) { tint in
          ShowcaseOption(title: tint.title) {
            Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB(tint: tint.style))
          }
        }
        ShowcaseOption(title: .optionDisabled) {
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB).disabled(true)
        }
      }
    }

    ShowcaseGroup(title: .iconButtonsGroupFabControlSize) {
      ShowcaseOptions {
        ForEach(ShowcaseControlSize.allCases) { size in
          ShowcaseOption(title: size.title) {
            Button(.iconButtonsAdd, systemSymbol: .add) {}
              .buttonStyle(.dsFAB)
              .controlSize(size.controlSize)
          }
        }
      }
    }
  }
}
