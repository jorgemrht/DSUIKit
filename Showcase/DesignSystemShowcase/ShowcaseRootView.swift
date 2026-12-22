import DSUIKit
import SwiftUI

struct ShowcaseRootView: View {
  @Binding var appearance: ShowcaseAppearance
  @Binding var theme: ShowcaseTheme
  @Binding var language: ShowcaseLanguage
  @Binding var selection: ShowcaseSection?

  var body: some View {
    NavigationSplitView {
      ShowcaseSidebar(appearance: $appearance, theme: $theme, language: $language, selection: $selection)
    } detail: {
      ShowcaseDetail(selection: selection)
    }
  }
}

enum ShowcaseSection: CaseIterable, Identifiable, Hashable {
  case tokens
  case colors
  case theme
  case buttons
  case iconAndFAB
  case glass
  case textFields
  case textArea
  case forms
  case formControls
  case toggles
  case cards
  case cornerStyle
  case screenScroll
  case skeleton
  case labels
  case dividers
  case loadMore
  case banners
  case loading
  case progress
  case appUpdate
  case welcome
  case remoteImage
  #if !os(watchOS)
  case qrCode
  #endif

  var id: Self {
    self
  }

  var title: LocalizedStringResource {
    switch self {
    case .tokens: .rootSectionTokens
    case .colors: .rootSectionColors
    case .theme: .rootSectionTheme
    case .buttons: .rootSectionButtons
    case .iconAndFAB: .rootSectionIconAndFAB
    case .glass: .rootSectionGlass
    case .textFields: .rootSectionTextFields
    case .textArea: .rootSectionTextArea
    case .forms: .rootSectionForms
    case .formControls: .rootSectionFormControls
    case .toggles: .rootSectionToggles
    case .cards: .rootSectionCards
    case .cornerStyle: .rootSectionCornerStyle
    case .screenScroll: .rootSectionScreenScroll
    case .skeleton: .rootSectionSkeleton
    case .labels: .rootSectionLabels
    case .dividers: .rootSectionDividers
    case .loadMore: .rootSectionLoadMore
    case .banners: .rootSectionBanners
    case .loading: .rootSectionLoading
    case .progress: .rootSectionProgress
    case .appUpdate: .rootSectionAppUpdate
    case .welcome: .rootSectionWelcome
    case .remoteImage: .rootSectionRemoteImage
    #if !os(watchOS)
    case .qrCode: .rootSectionQrCode
    #endif
    }
  }

  @ViewBuilder
  var destination: some View {
    switch self {
    case .tokens: TokensShowcase()
    case .colors: ColorsShowcase()
    case .theme: ThemeShowcase()
    case .buttons: ButtonsShowcase()
    case .iconAndFAB: IconAndFABShowcase()
    case .glass: GlassShowcase()
    case .textFields: TextFieldsShowcase()
    case .textArea: TextAreaShowcase()
    case .forms: FormsShowcase()
    case .formControls: FormControlsShowcase()
    case .toggles: TogglesShowcase()
    case .cards: CardsShowcase()
    case .cornerStyle: CornerStyleShowcase()
    case .screenScroll: ScreenScrollShowcase()
    case .skeleton: SkeletonShowcase()
    case .labels: LabelsShowcase()
    case .dividers: DividersShowcase()
    case .loadMore: LoadMoreShowcase()
    case .banners: BannersShowcase()
    case .loading: LoadingShowcase()
    case .progress: ProgressShowcase()
    case .appUpdate: AppUpdateShowcase()
    case .welcome: WelcomeShowcase()
    case .remoteImage: RemoteImageShowcase()
    #if !os(watchOS)
    case .qrCode: QRCodeShowcase()
    #endif
    }
  }
}

struct ShowcasePage<Content: View, Background: ShapeStyle>: View {
  let background: Background
  @ViewBuilder let content: Content

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: .spacingM) {
        Group(subviews: content) { subviews in
          ForEach(subviews) { subview in
            subview

            if subview.id != subviews.last?.id {
              Divider()
            }
          }
        }
      }
      .padding(.spacingS)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(background)
  }
}

extension ShowcasePage where Background == DSBackgroundShapeStyle {
  init(@ViewBuilder content: () -> Content) {
    self.init(background: .dsBackground, content: content)
  }
}

struct ShowcaseGroup<Content: View>: View {
  let title: LocalizedStringResource
  @ViewBuilder let content: Content

  var body: some View {
    VStack(alignment: .leading, spacing: .spacingXXS) {
      Text(title)
        .font(.headline)
        .foregroundStyle(.dsLabel.secondary)
      content
    }
  }
}

extension View {
  func showcaseRowBackground() -> some View {
    #if os(iOS)
    listRowBackground(Color.dsGroupedBackgroundSecondary)
    #else
    self
    #endif
  }

  func showcaseSegmentedPicker() -> some View {
    #if os(watchOS)
    pickerStyle(.automatic)
    #else
    pickerStyle(.segmented)
    #endif
  }

  func showcaseConcentricContainer() -> some View {
    padding(.spacingS)
      .background(.dsBackground.secondary, in: .rect(cornerRadius: .cornerRadiusXXL))
      .containerShape(.rect(cornerRadius: .cornerRadiusXXL))
  }
}
