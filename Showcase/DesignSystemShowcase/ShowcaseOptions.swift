import DSUIKit
import SwiftUI

struct ShowcaseOptions<Content: View>: View {
  @ViewBuilder let content: Content

  var body: some View {
    LazyVGrid(
      columns: [GridItem(.adaptive(minimum: .controlSizeXL + .spacingS), spacing: .spacingS, alignment: .top)],
      alignment: .leading,
      spacing: .spacingS
    ) {
      content
    }
  }
}

struct ShowcaseOption<Content: View>: View {
  let title: LocalizedStringResource
  var alignment = HorizontalAlignment.center
  @ViewBuilder let content: Content

  var body: some View {
    VStack(alignment: alignment, spacing: .spacingXXXS) {
      content
      ShowcaseCaption(title)
        .multilineTextAlignment(alignment == .leading ? .leading : .center)
    }
  }
}

enum ShowcaseControlSize: CaseIterable, Identifiable {
  case small
  case regular
  case large

  var id: Self {
    self
  }

  var controlSize: ControlSize {
    switch self {
    case .small: .small
    case .regular: .regular
    case .large: .large
    }
  }

  var title: LocalizedStringResource {
    switch self {
    case .small: .optionControlSizeSmall
    case .regular: .optionControlSizeRegular
    case .large: .optionControlSizeLarge
    }
  }
}

extension DSButtonHierarchy {
  var title: LocalizedStringResource {
    switch self {
    case .primary: .optionHierarchyPrimary
    case .secondary: .optionHierarchySecondary
    case .tertiary: .optionHierarchyTertiary
    }
  }
}

enum ShowcaseFABTint: CaseIterable, Identifiable {
  case accent
  case secondaryAccent
  case tertiaryAccent

  var id: Self {
    self
  }

  var style: DSColorFamilyShapeStyle {
    switch self {
    case .accent: .dsAccent
    case .secondaryAccent: .dsSecondaryAccent
    case .tertiaryAccent: .dsTertiaryAccent
    }
  }

  var title: LocalizedStringResource {
    switch self {
    case .accent: .optionFabTintAccent
    case .secondaryAccent: .optionFabTintSecondaryAccent
    case .tertiaryAccent: .optionFabTintTertiaryAccent
    }
  }
}

extension DSBannerVariant {
  var title: LocalizedStringResource {
    switch self {
    case .success: .bannersSuccess
    case .warning: .bannersWarning
    case .error: .bannersError
    case .info: .bannersInfo
    }
  }
}
