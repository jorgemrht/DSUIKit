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
    ShowcaseGroup(title: .cardsGroupBackground) {
      card(.cardsTitleBackground).dsCard(.background)
    }

    ShowcaseGroup(title: .cardsGroupShadow) {
      card(.cardsTitleShadow).dsCard(.shadow)
    }

    ShowcaseGroup(title: .cardsGroupBordered) {
      card(.cardsTitleBordered).dsCard(.bordered)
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
        .buttonStyle(.dsCard(.shadow, showsBorder: true))

        Button {} label: {
          card(.cardsTitleButton)
        }
        .buttonStyle(.dsCard(.bordered))
        .disabled(true)
      }
    }

    #if !os(tvOS) && !os(watchOS)
    ShowcaseGroup(title: .cardsGroupGroupBox) {
      VStack(spacing: .spacingS) {
        ForEach(DSCardVariant.allCases, id: \.self) { variant in
          GroupBox {
            Text(.cardsGroupBoxContent)
              .foregroundStyle(.dsLabel.secondary)
              .frame(maxWidth: .infinity, alignment: .leading)
          } label: {
            Text(.cardsTitleGroupBox)
          }
          .groupBoxStyle(.ds(variant))
        }
      }
    }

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
      .dsCardVariant(.shadow)
    }

    ShowcaseGroup(title: .cardsGroupCustomPadding) {
      card(.cardsTitleCustomPadding).dsCard(.bordered, padding: .showcaseCompactCard)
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
      card(.cardsTitleTinted).dsCard(.background, appearance: .tinted(.dsAccent.background))
    }

    ShowcaseGroup(title: .cardsGroupGroupedAppearance) {
      VStack(spacing: .spacingS) {
        card(.cardsTitleBackground).dsCard(.background)
        card(.cardsTitleShadow).dsCard(.shadow)
        card(.cardsTitleBordered).dsCard(.bordered)
      }
      .dsCardAppearance(.grouped)
      .padding(.showcaseContainer)
      .modifier(GroupedBackgroundSample())
    }

    ShowcaseGroup(title: .cardsGroupCustomAppearance) {
      VStack(spacing: .spacingS) {
        card(.cardsTitleBackground).dsCard(.background, appearance: .showcaseCustom)
        card(.cardsTitleShadow).dsCard(.shadow, appearance: .showcaseCustom)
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
    VStack(spacing: .spacingS) {
      VStack(spacing: .spacingXXS) {
        Text(.cardsDropPrompt)
        Text(.cardsDropCount(droppedCount))
          .foregroundStyle(.dsLabel.secondary)
      }
      .frame(maxWidth: .infinity)
      .dsDropZone(for: URL.self) { urls, _ in
        droppedCount += urls.count
      }

      PasteButton(payloadType: URL.self) { urls in
        droppedCount += urls.count
      }
      .buttonBorderShape(.capsule)
    }
  }
}
#endif

private struct GroupedBackgroundSample: ViewModifier {
  @Environment(\.showcaseTheme) private var theme

  func body(content: Content) -> some View {
    content.background(background, in: .rect(cornerRadius: .cornerRadiusXL))
  }

  private var background: AnyShapeStyle {
    #if os(visionOS)
    theme == .default ? AnyShapeStyle(.clear) : AnyShapeStyle(.dsGroupedBackground)
    #else
    AnyShapeStyle(.dsGroupedBackground)
    #endif
  }
}

private extension DSCardAppearance {
  static let showcaseCustom = DSCardAppearance(
    background: .dsSuccess.background,
    secondaryBackground: showcaseSecondaryBackground,
    border: .dsSuccess,
    shadow: .showcaseCustom
  )

  private static var showcaseSecondaryBackground: some ShapeStyle {
    #if os(visionOS)
    Color.dsGroupedBackgroundSecondary
    #else
    .dsBackground
    #endif
  }
}

private extension CGFloat {
  static var showcaseCompactCard: CGFloat {
    #if os(watchOS)
    .spacingXXS
    #else
    .spacingXS
    #endif
  }
}

private extension DSShadow {
  static let showcaseCustom = DSShadow(color: .dsAccent, radius: .spacingXS, x: .spacingXXXS, y: .spacingXXS)
}
