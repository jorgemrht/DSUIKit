import dsUIkit
import SwiftUI

struct GlassShowcase: View {
  var body: some View {
    ShowcasePage(background: glassBackground) {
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

  private var glassBackground: LinearGradient {
    LinearGradient(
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
        ForEach(DSIconButtonProminence.allCases, id: \.self) { prominence in
          ShowcaseOption(title: prominence.title) {
            Button(.glassSearch, systemSymbol: .search) {}.buttonStyle(.dsGlassIcon(prominence: prominence))
          }
        }
        ShowcaseOption(title: .optionDisabled) {
          Button(.glassSearch, systemSymbol: .search) {}.buttonStyle(.dsGlassIcon).disabled(true)
        }
      }
    }

    ShowcaseGroup(title: .glassGroupDestructiveRole) {
      ShowcaseOptions {
        ForEach(DSIconButtonProminence.allCases, id: \.self) { prominence in
          ShowcaseOption(title: prominence.title) {
            Button(.glassDelete, systemSymbol: .trash, role: .destructive) {}
              .buttonStyle(.dsGlassIcon(prominence: prominence))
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
        ForEach(DSFABVariant.allCases, id: \.self) { variant in
          ShowcaseOption(title: variant.title) {
            Button(.glassAdd, systemSymbol: .add) {}.buttonStyle(.dsGlassFAB(variant: variant))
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
