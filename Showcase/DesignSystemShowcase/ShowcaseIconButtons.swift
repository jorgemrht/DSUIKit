import DSUIKit
import SwiftUI

struct IconButtonsShowcase: View {
  var body: some View {
    ShowcasePage {
      iconButtons
      primaryButtons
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
        ForEach([DSButtonHierarchy.secondary, .tertiary], id: \.self) { hierarchy in
          ShowcaseOption(title: hierarchy.title) {
            DSIconButton(.iconButtonsDelete, systemSymbol: .trash, hierarchy: hierarchy, role: .destructive) {}
          }
        }
      }
    }

    ShowcaseGroup(title: .iconButtonsGroupTint) {
      ShowcaseOptions {
        ForEach(DSButtonHierarchy.allCases, id: \.self) { hierarchy in
          ShowcaseOption(title: hierarchy.title) {
            Button(.iconButtonsFavorite, systemSymbol: .heart) {}
              .buttonStyle(.dsIcon(hierarchy: hierarchy, tint: .dsWarning))
          }
        }
      }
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
  private var primaryButtons: some View {
    ShowcaseGroup(title: .iconButtonsGroupPrimaryTint) {
      ShowcaseOptions {
        ShowcaseOption(title: .optionTintAccent) {
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsIcon(hierarchy: .primary, tint: .dsAccent))
        }
        ShowcaseOption(title: .optionTintSuccess) {
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsIcon(hierarchy: .primary, tint: .dsSuccess))
        }
        ShowcaseOption(title: .optionDisabled) {
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsIcon(hierarchy: .primary)).disabled(true)
        }
      }
    }

    ShowcaseGroup(title: .iconButtonsGroupPrimaryControlSize) {
      ShowcaseOptions {
        ForEach(ShowcaseControlSize.allCases) { size in
          ShowcaseOption(title: size.title) {
            Button(.iconButtonsAdd, systemSymbol: .add) {}
              .buttonStyle(.dsIcon(hierarchy: .primary))
              .controlSize(size.controlSize)
          }
        }
      }
    }
  }
}
