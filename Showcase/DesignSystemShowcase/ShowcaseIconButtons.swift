import dsUIkit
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
        ForEach(DSIconButtonProminence.allCases, id: \.self) { prominence in
          ShowcaseOption(title: prominence.title) {
            DSIconButton(.iconButtonsSearch, systemSymbol: .search, prominence: prominence) {}
          }
        }
        ShowcaseOption(title: .optionDisabled) {
          DSIconButton(.iconButtonsSearch, systemSymbol: .search) {}.disabled(true)
        }
      }
    }

    ShowcaseGroup(title: .iconButtonsGroupDestructiveRole) {
      ShowcaseOptions {
        ForEach(DSIconButtonProminence.allCases, id: \.self) { prominence in
          ShowcaseOption(title: prominence.title) {
            DSIconButton(.iconButtonsDelete, systemSymbol: .trash, prominence: prominence, role: .destructive) {}
          }
        }
      }
    }

    ShowcaseGroup(title: .iconButtonsGroupTint) {
      Button(.iconButtonsFavorite, systemSymbol: .heart) {}
        .buttonStyle(.dsIcon(prominence: .secondary, tint: .dsWarning))
    }

    ShowcaseGroup(title: .iconButtonsGroupIconButtonControlSize) {
      ShowcaseOptions {
        ForEach(ShowcaseControlSize.allCases) { size in
          ShowcaseOption(title: size.title) {
            Button(role: .close) {}
              .buttonStyle(.dsIcon(prominence: .secondary))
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
        ForEach(DSFABVariant.allCases, id: \.self) { variant in
          ShowcaseOption(title: variant.title) {
            Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB(variant: variant))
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
