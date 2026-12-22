import DSUIKit
import SwiftUI

struct ThemeShowcase: View {
  @State private var sample = ThemeSample.lagoon

  var body: some View {
    ShowcasePage {
      Picker(.themeSampleTitle, selection: $sample) {
        ForEach(ThemeSample.allCases) { sample in
          Text(sample.title).tag(sample)
        }
      }
      .showcaseSegmentedPicker()

      ShowcaseGroup(title: .themeGroupApplied) {
        ShowcaseCaption(.themeAppliedCaption)
        ThemedComponents()
          .dsTheme(sample.theme)
      }

      ShowcaseGroup(title: .themeGroupValues) {
        ShowcaseCaption(.themeValuesCaption)
        ThemeValuesList()
          .dsTheme(sample.theme)
      }

      colorOnlyAPIs
      colorStatics
      undeclaredLevel
    }
  }
}

private extension ThemeShowcase {
  var colorOnlyAPIs: some View {
    ShowcaseGroup(title: .themeGroupColorAPIs) {
      ShowcaseCaption(.themeColorAPIsCaption)
      ShowcaseOptions {
        ShowcaseOption(title: .themeColorAPIsTint) {
          ProgressView(value: 0.6)
            .progressViewStyle(.linear)
            .tint(.dsAccent)
          code(".tint(.dsAccent)")
        }

        ShowcaseOption(title: .themeColorAPIsShadow) {
          RoundedRectangle(cornerRadius: .cornerRadiusM)
            .fill(.dsGroupedBackground.secondary)
            .frame(width: .controlSizeM, height: .controlSizeM)
            .shadow(color: .dsShadow, radius: .spacingXXS, y: .spacingXXXS)
          code(".shadow(color: .dsShadow, radius: .spacingXXS, y: .spacingXXXS)")
        }

        #if !os(visionOS)
        ShowcaseOption(title: .themeColorAPIsGlass) {
          Image(systemSymbol: .star)
            .foregroundStyle(.dsSecondaryAccent.prominentLabel)
            .frame(width: .controlSizeM, height: .controlSizeM)
            .glassEffect(.regular.tint(.dsSecondaryAccent), in: .circle)
          code("Glass.regular.tint(.dsSecondaryAccent)")
        }
        #endif
      }
    }
  }

  var colorStatics: some View {
    ShowcaseGroup(title: .themeGroupColorStatics) {
      ShowcaseCaption(.themeColorStaticsCaption)
      ForEach(ColorStaticSample.all) { sample in
        ShowcaseCodeRow(code: sample.name) {
          ShowcaseSwatch(style: sample.color)
        }
      }
    }
  }

  var undeclaredLevel: some View {
    ShowcaseGroup(title: .themeGroupLevels) {
      ShowcaseCaption(.themeLevelsCaption)

      ShowcaseCodeRow(code: ".dsLabel.quaternary", detail: Text(.themeLevelsRole)) {
        Image(systemSymbol: .star)
          .resizable()
          .scaledToFit()
          .foregroundStyle(.dsLabel.quaternary)
          .frame(width: .iconSizeL, height: .iconSizeL)
      }

      ShowcaseCodeRow(code: ".dsLabel.quinary", detail: Text(.themeLevelsSwiftUI)) {
        Image(systemSymbol: .star)
          .resizable()
          .scaledToFit()
          .foregroundStyle(.dsLabel.quinary)
          .frame(width: .iconSizeL, height: .iconSizeL)
      }
    }
  }

  func code(_ text: String) -> some View {
    Text(verbatim: text)
      .font(.caption2.monospaced())
      .foregroundStyle(.dsLabel)
  }
}
