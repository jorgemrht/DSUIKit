import dsUIkit
import SwiftUI

struct IconAndFABShowcase: View {
  var body: some View {
    ShowcasePage {
      iconButtons
      iconButtonSizing
      fabs
      fabSizing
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

    ShowcaseGroup(title: .iconButtonsGroupIconButtonAppearance) {
      ShowcaseOptions {
        ShowcaseOption(title: .iconButtonsAppearanceContainer) {
          DSIconButton(
            .iconButtonsFavorite,
            systemSymbol: .heart,
            appearance: .filled(.dsWarning.background, foreground: .dsWarning.label)
          ) {}
        }
        ShowcaseOption(title: .iconButtonsAppearancePlain) {
          Button(.iconButtonsShare, systemSymbol: .share) {}
            .buttonStyle(.dsIcon(appearance: .plain(.dsSuccess)))
        }
      }
    }
  }

  @ViewBuilder
  private var iconButtonSizing: some View {
    ShowcaseGroup(title: .iconButtonsGroupIconButtonSizes) {
      ShowcaseOptions {
        ForEach(DSButtonSize.allCases, id: \.self) { size in
          ShowcaseOption(title: size.title) {
            DSIconButton(.iconButtonsSearch, systemSymbol: .search, prominence: .secondary, size: size) {}
          }
        }
      }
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

    ShowcaseGroup(title: .iconButtonsGroupIconButtonCustomSize) {
      DSIconButton(
        .iconButtonsFavorite,
        systemSymbol: .heart,
        prominence: .secondary,
        diameter: .controlSizeXL,
        font: .title
      ) {}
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

    ShowcaseGroup(title: .iconButtonsGroupFabAppearance) {
      Button(.iconButtonsAdd, systemSymbol: .add) {}
        .buttonStyle(.dsFAB(appearance: .filled(.dsSuccess, foreground: .dsSuccess.prominentLabel)))
    }

    ShowcaseGroup(title: .iconButtonsGroupFabShadow) {
      ShowcaseOptions {
        ShowcaseOption(title: .iconButtonsShadowFloating) {
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB(shadow: .floating))
        }
        ShowcaseOption(title: .iconButtonsShadowRaised) {
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB(shadow: .raised))
        }
        ShowcaseOption(title: .iconButtonsShadowCustom) {
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB(shadow: .showcaseCustom))
        }
        ShowcaseOption(title: .iconButtonsShadowNone) {
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB(shadow: nil))
        }
      }
    }
  }

  @ViewBuilder
  private var fabSizing: some View {
    ShowcaseGroup(title: .iconButtonsGroupFabSizes) {
      ShowcaseOptions {
        ForEach(DSButtonSize.allCases, id: \.self) { size in
          ShowcaseOption(title: size.title) {
            Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB(size: size))
          }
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

extension DSShadow {
  static let showcaseCustom = DSShadow(color: .dsAccent, radius: .spacingXS, x: .spacingXXXS, y: .spacingXXS)
}
