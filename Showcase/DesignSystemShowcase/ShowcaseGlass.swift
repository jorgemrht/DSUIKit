import DSUIKit
import SwiftUI

struct GlassShowcase: View {
  var body: some View {
    ShowcasePage(background: LinearGradient.showcaseGlassBackdrop) {
      #if os(visionOS)
      Text(.glassUnavailable)
      #else
      texts
      icons
      iconSizing
      fabs
      #endif
    }
  }
}

private extension LinearGradient {
  static var showcaseGlassBackdrop: Self {
    Self(
      colors: [.dsInfoBackground, .dsSuccessBackground, .dsWarningBackground],
      startPoint: .topLeading,
      endPoint: .bottomTrailing
    )
  }
}

#if !os(visionOS)
private extension GlassShowcase {
  var texts: some View {
    ShowcaseGroup(title: .glassGroupText) {
      Button(.glassText) {}.buttonStyle(.dsGlass)
      Button(.glassTextProminent) {}.buttonStyle(.dsGlassProminent)
      Button(.glassText) {}.buttonStyle(.dsGlass).disabled(true)
    }
  }

  @ViewBuilder
  var icons: some View {
    ShowcaseGroup(title: .glassGroupIcon) {
      ShowcaseOptions {
        ForEach(DSButtonHierarchy.allCases, id: \.self) { hierarchy in
          ShowcaseOption(title: hierarchy.title) {
            Button(.glassSearch, systemSymbol: .search) {}.buttonStyle(.dsGlassIcon(hierarchy: hierarchy))
          }
        }
        ShowcaseOption(title: .optionDisabled) {
          Button(.glassSearch, systemSymbol: .search) {}.buttonStyle(.dsGlassIcon).disabled(true)
        }
      }
    }

    ShowcaseGroup(title: .glassGroupDestructiveRole) {
      ShowcaseOptions {
        ForEach(DSButtonHierarchy.allCases, id: \.self) { hierarchy in
          ShowcaseOption(title: hierarchy.title) {
            Button(.glassDelete, systemSymbol: .trash, role: .destructive) {}
              .buttonStyle(.dsGlassIcon(hierarchy: hierarchy))
          }
        }
      }
    }

    ShowcaseGroup(title: .glassGroupTint) {
      Button(.glassFavorite, systemSymbol: .heart) {}
        .buttonStyle(.dsGlassIcon(tint: .dsError))
    }

    ShowcaseGroup(title: .glassGroupButtonGroup) {
      ShowcaseOptions {
        ShowcaseOption(title: .glassGroupSpacingDefault) {
          DSGlassButtonGroup {
            glassPair
          }
        }
        ShowcaseOption(title: .glassGroupSpacingSmall) {
          DSGlassButtonGroup(spacing: .spacingXXXS) {
            glassPair
          }
        }
      }
    }
  }

  var iconSizing: some View {
    ShowcaseGroup(title: .glassGroupIconControlSize) {
      ShowcaseOptions {
        ForEach(ShowcaseControlSize.allCases) { size in
          ShowcaseOption(title: size.title) {
            Button(.glassSearch, systemSymbol: .search) {}
              .buttonStyle(.dsGlassIcon)
              .controlSize(size.controlSize)
          }
        }
      }
    }
  }

  @ViewBuilder
  var fabs: some View {
    ShowcaseGroup(title: .glassGroupFab) {
      ShowcaseOptions {
        ForEach(ShowcaseFABTint.allCases) { tint in
          ShowcaseOption(title: tint.title) {
            Button(.glassAdd, systemSymbol: .add) {}.buttonStyle(.dsGlassFAB(tint: tint.style))
          }
        }
        ShowcaseOption(title: .optionDisabled) {
          Button(.glassAdd, systemSymbol: .add) {}.buttonStyle(.dsGlassFAB).disabled(true)
        }
      }
    }
  }

  var glassPair: some View {
    HStack(spacing: .spacingXS) {
      Button(.glassSearch, systemSymbol: .search) {}.buttonStyle(.dsGlassIcon)
      Button(.glassShare, systemSymbol: .share) {}.buttonStyle(.dsGlassIcon)
    }
  }
}
#endif
