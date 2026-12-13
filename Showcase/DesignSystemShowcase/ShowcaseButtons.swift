import dsUIkit
import SwiftUI

struct ButtonsShowcase: View {
  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .buttonsGroupHierarchies) {
        Button(.buttonsPrimary) {}.buttonStyle(.dsPrimary)
        Button(.buttonsSecondary) {}.buttonStyle(.dsSecondary)
        Button(.buttonsBordered) {}.buttonStyle(.dsBordered)
        Button(.buttonsTertiary) {}.buttonStyle(.dsTertiary)
      }

      ShowcaseGroup(title: .buttonsGroupDestructiveRole) {
        Button(.buttonsDelete, role: .destructive) {}.buttonStyle(.dsPrimary)
        Button(.buttonsDelete, role: .destructive) {}.buttonStyle(.dsSecondary)
        Button(.buttonsDelete, role: .destructive) {}.buttonStyle(.dsBordered)
        Button(.buttonsDelete, role: .destructive) {}.buttonStyle(.dsTertiary)
      }

      ShowcaseGroup(title: .buttonsGroupCornerStyle) {
        Button(.buttonsCapsule) {}.buttonStyle(.dsPrimary)
        Button(.buttonsFixed) {}.buttonStyle(.dsPrimary(cornerStyle: .fixed(.cornerRadiusM)))
        VStack {
          Button(.buttonsConcentric) {}
            .buttonStyle(.dsPrimary(cornerStyle: .concentric(minimum: .cornerRadiusS)))
            .buttonSizing(.flexible)
        }
        .padding(.spacingXS)
        .background(.dsBackground.secondary, in: .rect(cornerRadius: .cornerRadiusXL))
        .containerShape(.rect(cornerRadius: .cornerRadiusXL))
      }

      ShowcaseGroup(title: .buttonsGroupSizes) {
        Button(.buttonsSmall) {}.buttonStyle(.dsPrimary(size: .small))
        Button(.buttonsMedium) {}.buttonStyle(.dsPrimary(size: .medium))
        Button(.buttonsLarge) {}.buttonStyle(.dsPrimary(size: .large))
      }

      ShowcaseGroup(title: .buttonsGroupFullWidth) {
        Button(.buttonsContinue) {}.buttonStyle(.dsPrimary)
          .buttonSizing(.flexible)
        Button(.buttonsWithIcon, systemSymbol: .checkmark) {}.buttonStyle(.dsBordered)
          .buttonSizing(.flexible)
      }

      ShowcaseGroup(title: .buttonsGroupDisabled) {
        Button(.buttonsPrimary) {}.buttonStyle(.dsPrimary).disabled(true)
        Button(.buttonsBordered) {}.buttonStyle(.dsBordered).disabled(true)
        Button(.buttonsTertiary) {}.buttonStyle(.dsTertiary).disabled(true)
      }
    }
  }
}

struct IconAndFABShowcase: View {
  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .iconButtonsGroupIconButton) {
        HStack(spacing: .spacingS) {
          DSIconButton(.iconButtonsSearch, systemSymbol: .search) {}
          DSIconButton(.iconButtonsSearch, systemSymbol: .search, prominence: .bordered) {}
          DSIconButton(.iconButtonsSearch, systemSymbol: .search, prominence: .primary) {}
          DSIconButton(.iconButtonsSearch, systemSymbol: .search, isEnabled: false) {}
        }
      }

      ShowcaseGroup(title: .iconButtonsGroupIconButtonSizes) {
        HStack(spacing: .spacingS) {
          Button(role: .close) {}.buttonStyle(.dsIcon(prominence: .bordered, size: .small))
          Button(role: .close) {}.buttonStyle(.dsIcon(prominence: .bordered, size: .medium))
          Button(role: .close) {}.buttonStyle(.dsIcon(prominence: .bordered, size: .large))
        }
      }

      ShowcaseGroup(title: .iconButtonsGroupFab) {
        HStack(spacing: .spacingS) {
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB)
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB(variant: .secondaryContainer))
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB(variant: .tertiaryContainer))
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB).disabled(true)
        }
      }

      ShowcaseGroup(title: .iconButtonsGroupFabSizes) {
        HStack(spacing: .spacingS) {
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB(size: .small))
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB(size: .medium))
          Button(.iconButtonsAdd, systemSymbol: .add) {}.buttonStyle(.dsFAB(size: .large))
        }
      }
    }
  }
}

struct GlassShowcase: View {
  var body: some View {
    ShowcasePage(background: glassBackground) {
      #if os(visionOS)
      Text(.glassUnavailable)
      #else
      ShowcaseGroup(title: .glassGroupIcon) {
        HStack(spacing: .spacingM) {
          Button(.glassSearch, systemSymbol: .search) {}.buttonStyle(.dsGlassIcon)
          Button(.glassSearch, systemSymbol: .search) {}.buttonStyle(.dsGlassIcon(prominence: .bordered))
          Button(.glassSearch, systemSymbol: .search) {}.buttonStyle(.dsGlassIcon(prominence: .primary))
        }
      }

      ShowcaseGroup(title: .glassGroupFab) {
        HStack(spacing: .spacingM) {
          Button(.glassAdd, systemSymbol: .add) {}.buttonStyle(.dsGlassFAB)
          Button(.glassAdd, systemSymbol: .add) {}.buttonStyle(.dsGlassFAB(variant: .secondaryContainer))
          Button(.glassAdd, systemSymbol: .add) {}.buttonStyle(.dsGlassFAB(variant: .tertiaryContainer))
        }
      }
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
