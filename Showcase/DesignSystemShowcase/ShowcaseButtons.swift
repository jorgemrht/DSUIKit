import DSUIKit
import SwiftUI

struct ButtonsShowcase: View {
  var body: some View {
    ShowcasePage {
      styles
      tints
      menus
      shapes
      sizing
      symbolsAndStates
    }
  }

  @ViewBuilder
  private var styles: some View {
    ShowcaseGroup(title: .buttonsGroupHierarchies) {
      Button(.buttonsPrimary) {}.buttonStyle(.dsPrimary)
      Button(.buttonsSecondary) {}.buttonStyle(.dsSecondary)
      Button(.buttonsTertiary) {}.buttonStyle(.dsTertiary)
    }

    ShowcaseGroup(title: .buttonsGroupDestructiveRole) {
      destructiveSample(.buttonsPrimary) {
        Button(.buttonsDelete, role: .destructive) {}.buttonStyle(.dsPrimary)
      }
      destructiveSample(.buttonsSecondary) {
        Button(.buttonsDelete, role: .destructive) {}.buttonStyle(.dsSecondary)
      }
      destructiveSample(.buttonsTertiary) {
        Button(.buttonsDelete, role: .destructive) {}.buttonStyle(.dsTertiary)
      }
    }
  }

  private func destructiveSample(
    _ title: LocalizedStringResource,
    @ViewBuilder content: () -> some View
  ) -> some View {
    VStack(alignment: .leading, spacing: .spacingXXXS) {
      content()
      ShowcaseCaption(title)
    }
  }

  @ViewBuilder
  private var menus: some View {
    ShowcaseGroup(title: .buttonsGroupCopy) {
      DSCopyButton(.buttonsCopyLink, copiedTitle: .buttonsCopied) {}
        .buttonStyle(.dsSecondary)

      DSCopyButton(.buttonsCopyLink, copiedTitle: .buttonsCopied) {}
        .labelStyle(.iconOnly)
        .buttonStyle(.dsTertiary)
    }

    #if !os(watchOS)
    ShowcaseGroup(title: .buttonsGroupMenu) {
      ForEach(DSButtonHierarchy.allCases, id: \.self) { hierarchy in
        Menu(.buttonsMenu) {
          Button(.buttonsMenuAction) {}
        }
        .menuStyle(.ds(hierarchy))
      }
    }
    #endif
  }

  private var tints: some View {
    ShowcaseGroup(title: .buttonsGroupTint) {
      Button(.buttonsTintSuccess) {}.buttonStyle(.dsPrimary(tint: .dsSuccess))
      Button(.buttonsTintWarning) {}.buttonStyle(.dsSecondary(tint: .dsWarning))
      Button(.buttonsTintInfo) {}.buttonStyle(.dsTertiary(tint: .dsInfo))
    }
  }

  @ViewBuilder
  private var shapes: some View {
    ShowcaseGroup(title: .buttonsGroupCornerStyle) {
      Button(.buttonsCapsule) {}.buttonStyle(.dsPrimary(cornerStyle: .capsule))
      Button(.buttonsFixed) {}.buttonStyle(.dsPrimary(cornerStyle: .fixed(.cornerRadiusM)))
      Button(.buttonsConcentric) {}.buttonStyle(.dsPrimary(cornerStyle: .concentric(minimum: .cornerRadiusS)))
    }

    ShowcaseGroup(title: .buttonsGroupInheritedCornerStyle) {
      VStack(alignment: .leading, spacing: .spacingXXS) {
        Button(.buttonsPrimary) {}.buttonStyle(.dsPrimary)
        Button(.buttonsSecondary) {}.buttonStyle(.dsSecondary)
      }
      .dsCornerStyle(.fixed(.cornerRadiusXS))
    }
  }

  @ViewBuilder
  private var sizing: some View {
    ShowcaseGroup(title: .buttonsGroupControlSize) {
      ForEach(ShowcaseControlSize.allCases) { size in
        Button(size.title) {}
          .buttonStyle(.dsPrimary)
          .controlSize(size.controlSize)
      }
    }

    ShowcaseGroup(title: .buttonsGroupFullWidth) {
      Button(.buttonsContinue) {}.buttonStyle(.dsPrimary)
        .buttonSizing(.flexible)
      Button(.buttonsWithIcon, systemSymbol: .checkmark) {}.buttonStyle(.dsSecondary)
        .buttonSizing(.flexible)
    }
  }

  @ViewBuilder
  private var symbolsAndStates: some View {
    ShowcaseGroup(title: .buttonsGroupSymbol) {
      Button(.buttonsWithIcon, systemSymbol: .checkmark) {}.buttonStyle(.dsPrimary)
      Button(.buttonsWiderIconSpacing, systemSymbol: .checkmark) {}
        .buttonStyle(.dsSecondary)
        .labelIconToTitleSpacing(.spacingS)
    }

    ShowcaseGroup(title: .buttonsGroupDisabled) {
      Button(.buttonsPrimary) {}.buttonStyle(.dsPrimary).disabled(true)
      Button(.buttonsSecondary) {}.buttonStyle(.dsSecondary).disabled(true)
      Button(.buttonsTertiary) {}.buttonStyle(.dsTertiary).disabled(true)
    }
  }
}
