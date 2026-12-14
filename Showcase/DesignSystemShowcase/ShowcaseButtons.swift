import dsUIkit
import SwiftUI

struct ButtonsShowcase: View {
  var body: some View {
    ShowcasePage {
      hierarchies
      appearances
      shapes
      sizing
      symbolsAndStates
    }
  }

  @ViewBuilder
  private var hierarchies: some View {
    ShowcaseGroup(title: .buttonsGroupHierarchies) {
      Button(.buttonsPrimary) {}.buttonStyle(.dsPrimary)
      Button(.buttonsSecondary) {}.buttonStyle(.dsSecondary)
      Button(.buttonsBordered) {}.buttonStyle(.dsBordered)
      Button(.buttonsTertiary) {}.buttonStyle(.dsTertiary)
    }

    ShowcaseGroup(title: .buttonsGroupDestructiveRole) {
      ShowcaseOption(title: .buttonsPrimary, alignment: .leading) {
        Button(.buttonsDelete, role: .destructive) {}.buttonStyle(.dsPrimary)
      }
      ShowcaseOption(title: .buttonsSecondary, alignment: .leading) {
        Button(.buttonsDelete, role: .destructive) {}.buttonStyle(.dsSecondary)
      }
      ShowcaseOption(title: .buttonsBordered, alignment: .leading) {
        Button(.buttonsDelete, role: .destructive) {}.buttonStyle(.dsBordered)
      }
      ShowcaseOption(title: .buttonsTertiary, alignment: .leading) {
        Button(.buttonsDelete, role: .destructive) {}.buttonStyle(.dsTertiary)
      }
    }
  }

  @ViewBuilder
  private var appearances: some View {
    ShowcaseGroup(title: .buttonsGroupAppearancePresets) {
      ForEach(ButtonAppearancePreset.allCases) { preset in
        Button(preset.title) {}.buttonStyle(.dsPrimary(appearance: preset.appearance))
      }
    }

    ShowcaseGroup(title: .buttonsGroupAppearanceFactories) {
      Button(.buttonsAppearanceFilled) {}
        .buttonStyle(.dsPrimary(appearance: .filled(.dsSuccess, foreground: .dsSuccess.prominentLabel)))
      Button(.buttonsAppearanceBordered) {}
        .buttonStyle(.dsBordered(appearance: .bordered(.dsWarning, border: .dsWarning)))
      Button(.buttonsAppearanceContainer) {}
        .buttonStyle(.dsPrimary(appearance: .filled(.dsInfo.background, foreground: .dsInfo.label)))
      Button(.buttonsAppearanceText) {}
        .buttonStyle(.dsTertiary(appearance: .text(.dsSecondaryAccent)))
      Button(.buttonsAppearancePlain) {}
        .buttonStyle(.dsTertiary(appearance: .plain(.dsTertiaryAccent)))
    }

    ShowcaseGroup(title: .buttonsGroupCustomAppearance) {
      Button(.buttonsCustomEnabled) {}
        .buttonStyle(.dsPrimary(appearance: .showcaseCustom))
      Button(.buttonsCustomDisabled) {}
        .buttonStyle(.dsPrimary(appearance: .showcaseCustom))
        .disabled(true)
      Button(.buttonsCustomWithoutBackground) {}
        .buttonStyle(.dsPrimary(appearance: .showcaseCustomWithoutBackground))
    }
  }

  @ViewBuilder
  private var shapes: some View {
    ShowcaseGroup(title: .buttonsGroupCornerStyle) {
      Button(.buttonsCapsule) {}.buttonStyle(.dsPrimary)
      Button(.buttonsFixed) {}.buttonStyle(.dsPrimary(cornerStyle: .fixed(.cornerRadiusM)))
      Button(.buttonsConcentric) {}.buttonStyle(.dsPrimary(cornerStyle: .concentric(minimum: .cornerRadiusS)))
    }

    ShowcaseGroup(title: .buttonsGroupInheritedCornerStyle) {
      VStack(alignment: .leading, spacing: .spacingXXS) {
        Button(.buttonsPrimary) {}.buttonStyle(.dsPrimary)
        Button(.buttonsBordered) {}.buttonStyle(.dsBordered)
      }
      .dsCornerStyle(.fixed(.cornerRadiusXS))
    }
  }

  @ViewBuilder
  private var sizing: some View {
    ShowcaseGroup(title: .buttonsGroupSizes) {
      ForEach(DSButtonSize.allCases, id: \.self) { size in
        Button(size.title) {}.buttonStyle(.dsPrimary(size: size))
      }
    }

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
      Button(.buttonsWithIcon, systemSymbol: .checkmark) {}.buttonStyle(.dsBordered)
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
      Button(.buttonsBordered) {}.buttonStyle(.dsBordered).disabled(true)
      Button(.buttonsTertiary) {}.buttonStyle(.dsTertiary).disabled(true)
    }
  }
}

private enum ButtonAppearancePreset: CaseIterable, Identifiable {
  case primary
  case secondary
  case bordered
  case tertiary
  case plain
  case primaryContainer
  case secondaryContainer
  case tertiaryContainer
  case destructivePrimary
  case destructiveSecondary
  case destructiveBordered
  case destructiveTertiary

  var id: Self {
    self
  }

  var title: LocalizedStringResource {
    switch self {
    case .primary: .buttonsPresetPrimary
    case .secondary: .buttonsPresetSecondary
    case .bordered: .buttonsPresetBordered
    case .tertiary: .buttonsPresetTertiary
    case .plain: .buttonsPresetPlain
    case .primaryContainer: .buttonsPresetPrimaryContainer
    case .secondaryContainer: .buttonsPresetSecondaryContainer
    case .tertiaryContainer: .buttonsPresetTertiaryContainer
    case .destructivePrimary: .buttonsPresetDestructivePrimary
    case .destructiveSecondary: .buttonsPresetDestructiveSecondary
    case .destructiveBordered: .buttonsPresetDestructiveBordered
    case .destructiveTertiary: .buttonsPresetDestructiveTertiary
    }
  }

  var appearance: DSButtonAppearance {
    switch self {
    case .primary: .primary
    case .secondary: .secondary
    case .bordered: .bordered
    case .tertiary: .tertiary
    case .plain: .plain
    case .primaryContainer: .primaryContainer
    case .secondaryContainer: .secondaryContainer
    case .tertiaryContainer: .tertiaryContainer
    case .destructivePrimary: .destructivePrimary
    case .destructiveSecondary: .destructiveSecondary
    case .destructiveBordered: .destructiveBordered
    case .destructiveTertiary: .destructiveTertiary
    }
  }
}

private extension DSButtonAppearance {
  static let showcaseCustom = DSButtonAppearance(
    foreground: .dsInfo.prominentLabel,
    background: Color.dsInfo,
    pressedOverlay: .dsInfo.label,
    pressedForeground: Color.dsInfoBackground,
    border: Color.dsInfoLabel,
    pressedOverlayOpacity: .opacityPressedFill,
    disabledForeground: .dsLabel.tertiary,
    disabledBackground: Color.dsInfoBackground,
    disabledBorder: Color.dsInfo
  )

  static let showcaseCustomWithoutBackground = DSButtonAppearance(
    foreground: .dsWarning,
    background: nil,
    pressedOverlay: .dsWarning,
    border: Color.dsWarning,
    disabledBackground: nil
  )
}
