import dsUIkit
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

extension DSButtonSize {
  var title: LocalizedStringResource {
    switch self {
    case .small: .optionSizeSmall
    case .medium: .optionSizeMedium
    case .large: .optionSizeLarge
    }
  }
}

extension DSIconButtonProminence {
  var title: LocalizedStringResource {
    switch self {
    case .plain: .optionProminencePlain
    case .secondary: .optionProminenceSecondary
    case .primary: .optionProminencePrimary
    }
  }
}

extension DSFABVariant {
  var title: LocalizedStringResource {
    switch self {
    case .primaryContainer: .optionFabVariantPrimaryContainer
    case .secondaryContainer: .optionFabVariantSecondaryContainer
    case .tertiaryContainer: .optionFabVariantTertiaryContainer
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
