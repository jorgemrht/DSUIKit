import DSUIKit
import SwiftUI

struct CardsShowcase: View {
  var body: some View {
    ShowcasePage {
      variants
      corners
      appearances
    }
  }

  @ViewBuilder
  private var variants: some View {
    ShowcaseGroup(title: .cardsGroupFilled) {
      card(.cardsTitleFilled).dsCard(.filled)
    }

    ShowcaseGroup(title: .cardsGroupElevated) {
      card(.cardsTitleElevated).dsCard(.elevated)
    }

    ShowcaseGroup(title: .cardsGroupBordered) {
      card(.cardsTitleBordered).dsCard(.bordered)
    }

    ShowcaseGroup(title: .cardsGroupGlass) {
      VStack(spacing: .spacingS) {
        card(.cardsTitleGlass).dsCard(.glass)
        card(.cardsTitleGlassBorder).dsCard(.glass, showsBorder: true)
        Button {} label: {
          card(.cardsTitleGlassInteractive).dsCard(.glass, isInteractive: true)
        }
        .buttonStyle(.plain)
      }
      .padding(.spacingS)
      .background(
        LinearGradient.showcaseGlassBackdrop,
        in: .rect(cornerRadius: .cornerRadiusXL)
      )
    }

    ShowcaseGroup(title: .cardsGroupButton) {
      VStack(spacing: .spacingS) {
        Button {} label: {
          card(.cardsTitleButton)
        }
        .buttonStyle(.dsCard)

        Button {} label: {
          card(.cardsTitleButton)
        }
        .buttonStyle(.dsCard(.glass, showsBorder: true))

        Button {} label: {
          card(.cardsTitleButton)
        }
        .buttonStyle(.dsCard(.bordered))
        .disabled(true)
      }
    }

    #if !os(tvOS) && !os(watchOS)
    ShowcaseGroup(title: .cardsGroupDropZone) {
      DropZoneSample()
    }
    #endif

    ShowcaseGroup(title: .cardsGroupInheritedVariant) {
      VStack(spacing: .spacingS) {
        card(.cardsTitleFirst).dsCard()
        card(.cardsTitleSecond).dsCard()
        card(.cardsTitleExplicitBordered).dsCard(.bordered)
      }
      .dsCardVariant(.elevated)
    }

    ShowcaseGroup(title: .cardsGroupCustomPadding) {
      card(.cardsTitleCustomPadding).dsCard(.bordered, padding: .spacingXS)
    }
  }

  @ViewBuilder
  private var corners: some View {
    ShowcaseGroup(title: .cardsGroupFixedCorners) {
      card(.cardsTitleFixed).dsCard(.bordered, cornerStyle: .fixed(.cornerRadiusXS))
    }

    ShowcaseGroup(title: .cardsGroupConcentricCorners) {
      card(.cardsTitleConcentric)
        .dsCard(.bordered, cornerStyle: .concentric())
        .showcaseConcentricContainer()
    }

    ShowcaseGroup(title: .cardsGroupCapsuleCorners) {
      card(.cardsTitleCapsule).dsCard(.bordered, cornerStyle: .capsule)
    }
  }

  @ViewBuilder
  private var appearances: some View {
    ShowcaseGroup(title: .cardsGroupTintedAppearance) {
      card(.cardsTitleTinted).dsCard(.filled, appearance: .tinted(.dsAccent.background))
    }

    ShowcaseGroup(title: .cardsGroupGroupedAppearance) {
      VStack(spacing: .spacingS) {
        card(.cardsTitleFilled).dsCard(.filled)
        card(.cardsTitleElevated).dsCard(.elevated)
        card(.cardsTitleBordered).dsCard(.bordered)
      }
      .dsCardAppearance(.grouped)
      .padding(.spacingS)
      .background(.dsGroupedBackground, in: .rect(cornerRadius: .cornerRadiusXL))
    }

    ShowcaseGroup(title: .cardsGroupCustomAppearance) {
      VStack(spacing: .spacingS) {
        card(.cardsTitleFilled).dsCard(.filled, appearance: .showcaseCustom)
        card(.cardsTitleElevated).dsCard(.elevated, appearance: .showcaseCustom)
        card(.cardsTitleBordered).dsCard(.bordered, appearance: .showcaseCustom)
      }
    }
  }

  private func card(_ title: LocalizedStringResource) -> some View {
    VStack(alignment: .leading, spacing: .spacingXXS) {
      Text(title)
        .font(.headline)
      Text(.cardsClippedContent)
        .foregroundStyle(.dsLabel.secondary)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

#if !os(tvOS) && !os(watchOS)
private struct DropZoneSample: View {
  @State private var droppedCount = 0

  var body: some View {
    VStack(spacing: .spacingXXS) {
      Text(.cardsDropPrompt)
      Text(.cardsDropCount(droppedCount))
        .foregroundStyle(.dsLabel.secondary)
    }
    .frame(maxWidth: .infinity)
    .dsDropZone(for: URL.self) { urls, _ in
      droppedCount += urls.count
    }
  }
}
#endif

private extension DSCardAppearance {
  static let showcaseCustom = DSCardAppearance(
    filledContainer: .dsSuccess.background,
    container: .dsBackground,
    border: .dsSuccess,
    shadow: .showcaseCustom
  )
}

private extension DSShadow {
  static let showcaseCustom = DSShadow(color: .dsAccent, radius: .spacingXS, x: .spacingXXXS, y: .spacingXXS)
}
