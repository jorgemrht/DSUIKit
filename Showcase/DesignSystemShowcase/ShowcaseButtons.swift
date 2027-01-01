import DSUIKit
import SwiftUI

struct ButtonsShowcase: View {
  @State private var isBusy = false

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
        .buttonStyle(.dsIcon)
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

    busy

    ShowcaseGroup(title: .buttonsGroupDisabled) {
      Button(.buttonsPrimary) {}.buttonStyle(.dsPrimary).disabled(true)
      Button(.buttonsSecondary) {}.buttonStyle(.dsSecondary).disabled(true)
      Button(.buttonsTertiary) {}.buttonStyle(.dsTertiary).disabled(true)
    }
  }

  private var busy: some View {
    ShowcaseGroup(title: .buttonsGroupBusy) {
      ShowcaseCaption(.buttonsBusyCaption)
      Button(.buttonsSignIn, action: work).buttonStyle(.dsPrimary)
        .buttonSizing(.flexible)
        .dsBusy(isBusy, title: .buttonsSigningIn)
      Button(.buttonsWithIcon, systemSymbol: .checkmark, action: work).buttonStyle(.dsSecondary)
        .dsBusy(isBusy)
      DSIconButton(.feedbackSend, systemSymbol: .send, hierarchy: .primary, action: work)
        .dsBusy(isBusy)
    }
    .task(id: isBusy) {
      guard isBusy else { return }
      try? await Task.sleep(for: .seconds(3))
      isBusy = false
    }
  }

  private func work() {
    isBusy = true
  }
}
