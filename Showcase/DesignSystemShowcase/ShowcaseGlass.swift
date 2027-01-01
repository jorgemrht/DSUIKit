import DSUIKit
import SwiftUI

struct GlassShowcase: View {
  var body: some View {
    ShowcasePage(background: LinearGradient.showcaseGlassBackdrop) {
      #if os(visionOS)
      ContentUnavailableView {
        Label {
          Text(.glassUnavailable)
        } icon: {
          Image(systemSymbol: .unavailable)
        }
      }
      #else
      texts
      icons
      iconSizing
      primaryIcons
      iconAboveContent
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
      Button(.glassDelete, role: .destructive) {}.buttonStyle(.dsGlass)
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
        ForEach([DSButtonHierarchy.secondary, .tertiary], id: \.self) { hierarchy in
          ShowcaseOption(title: hierarchy.title) {
            Button(.glassDelete, systemSymbol: .trash, role: .destructive) {}
              .buttonStyle(.dsGlassIcon(hierarchy: hierarchy))
          }
        }
      }
    }

    ShowcaseGroup(title: .glassGroupTint) {
      ShowcaseOptions {
        ForEach(DSButtonHierarchy.allCases, id: \.self) { hierarchy in
          ShowcaseOption(title: hierarchy.title) {
            Button(.glassFavorite, systemSymbol: .heart) {}
              .buttonStyle(.dsGlassIcon(hierarchy: hierarchy, tint: .dsWarning))
          }
        }
      }
    }

    ShowcaseGroup(title: .glassGroupButtonGroup) {
      ShowcaseOptions(minimumWidth: .controlSizeXL * 2) {
        ShowcaseOption(title: .glassGroupSpacingDefault) {
          GlassEffectContainer(spacing: .spacingS) {
            glassPair
          }
        }
        ShowcaseOption(title: .glassGroupSpacingSmall) {
          GlassEffectContainer(spacing: .spacingXXXS) {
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

  var primaryIcons: some View {
    ShowcaseGroup(title: .glassGroupPrimaryTint) {
      ShowcaseOptions {
        ShowcaseOption(title: .optionTintAccent) {
          Button(.glassAdd, systemSymbol: .add) {}.buttonStyle(.dsGlassIcon(hierarchy: .primary, tint: .dsAccent))
        }
        ShowcaseOption(title: .optionTintSuccess) {
          Button(.glassAdd, systemSymbol: .add) {}.buttonStyle(.dsGlassIcon(hierarchy: .primary, tint: .dsSuccess))
        }
        ShowcaseOption(title: .optionDisabled) {
          Button(.glassAdd, systemSymbol: .add) {}.buttonStyle(.dsGlassIcon(hierarchy: .primary)).disabled(true)
        }
      }
    }
  }

  var iconAboveContent: some View {
    ShowcaseGroup(title: .glassGroupAboveContent) {
      Text(.glassContentBelow)
        .frame(maxWidth: .infinity, minHeight: .controlSizeXL * 2, alignment: .topLeading)
        .dsCard()
        .overlay(alignment: .bottomTrailing) {
          Button(.glassAdd, systemSymbol: .add) {}
            .buttonStyle(.dsGlassIcon(hierarchy: .primary))
            .controlSize(.large)
            .padding(.spacingS)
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
