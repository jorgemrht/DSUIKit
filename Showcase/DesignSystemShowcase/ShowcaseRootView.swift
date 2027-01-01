import DSUIKit
import SwiftUI

struct ShowcaseRootView: View {
  @Binding var appearance: ShowcaseAppearance
  @Binding var theme: ShowcaseTheme
  @Binding var language: ShowcaseLanguage
  @Binding var selection: ShowcaseSection?

  @Environment(\.horizontalSizeClass) private var horizontalSizeClass

  var body: some View {
    NavigationSplitView {
      ShowcaseSidebar(
        appearance: $appearance,
        theme: $theme,
        language: $language,
        selection: $selection,
        fillsRows: horizontalSizeClass == .compact
      )
    } detail: {
      ShowcaseDetail(selection: selection)
    }
  }
}

enum ShowcaseSection: CaseIterable, Identifiable, Hashable {
  case tokens
  case colors
  case buttons
  case iconButtons
  case glass
  case textFields
  case textArea
  case forms
  case formControls
  case toggles
  case cards
  case cornerStyle
  case screenScroll
  case fittedSheet
  case skeleton
  case labels
  case dividers
  case loadMore
  case banners
  case loading
  case progress
  case appUpdate
  case message
  case remoteImage
  #if !os(tvOS) && !os(watchOS)
  case feedback
  #endif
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
    case .buttons: .rootSectionButtons
    case .iconButtons: .rootSectionIconButtons
    case .glass: .rootSectionGlass
    case .textFields: .rootSectionTextFields
    case .textArea: .rootSectionTextArea
    case .forms: .rootSectionForms
    case .formControls: .rootSectionFormControls
    case .toggles: .rootSectionToggles
    case .cards: .rootSectionCards
    case .cornerStyle: .rootSectionCornerStyle
    case .screenScroll: .rootSectionScreenScroll
    case .fittedSheet: .rootSectionFittedSheet
    case .skeleton: .rootSectionSkeleton
    case .labels: .rootSectionLabels
    case .dividers: .rootSectionDividers
    case .loadMore: .rootSectionLoadMore
    case .banners: .rootSectionBanners
    case .loading: .rootSectionLoading
    case .progress: .rootSectionProgress
    case .appUpdate: .rootSectionAppUpdate
    case .message: .rootSectionMessage
    case .remoteImage: .rootSectionRemoteImage
    #if !os(tvOS) && !os(watchOS)
    case .feedback: .rootSectionFeedback
    #endif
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
    case .buttons: ButtonsShowcase()
    case .iconButtons: IconButtonsShowcase()
    case .glass: GlassShowcase()
    case .textFields: TextFieldsShowcase()
    case .textArea: TextAreaShowcase()
    case .forms: FormsShowcase()
    case .formControls: FormControlsShowcase()
    case .toggles: TogglesShowcase()
    case .cards: CardsShowcase()
    case .cornerStyle: CornerStyleShowcase()
    case .screenScroll: ScreenScrollShowcase()
    case .fittedSheet: FittedSheetShowcase()
    case .skeleton: SkeletonShowcase()
    case .labels: LabelsShowcase()
    case .dividers: DividersShowcase()
    case .loadMore: LoadMoreShowcase()
    case .banners: BannersShowcase()
    case .loading: LoadingShowcase()
    case .progress: ProgressShowcase()
    case .appUpdate: AppUpdateShowcase()
    case .message: MessageShowcase()
    case .remoteImage: RemoteImageShowcase()
    #if !os(tvOS) && !os(watchOS)
    case .feedback: FeedbackShowcase()
    #endif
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
    VStack(alignment: .leading, spacing: .spacingXS) {
      Text(title)
        .font(.headline)
        .foregroundStyle(.dsLabel.secondary)
        .accessibilityAddTraits(.isHeader)
        .showcaseFocusStop()
      content
    }
  }
}

#if os(tvOS)
private struct ShowcaseFocusStop: ViewModifier {
  @FocusState private var isFocused: Bool

  func body(content: Content) -> some View {
    content
      .background(isFocused ? AnyShapeStyle(.dsFill) : AnyShapeStyle(.clear), in: .rect(cornerRadius: .cornerRadiusS))
      .focusable()
      .focused($isFocused)
  }
}
#endif

extension View {
  func showcaseFocusStop() -> some View {
    #if os(tvOS)
    modifier(ShowcaseFocusStop())
    #else
    self
    #endif
  }

  func showcaseRowBackground(isVisible: Bool) -> some View {
    #if os(iOS)
    listRowBackground(isVisible ? Color.dsGroupedBackgroundSecondary : nil)
    #else
    self
    #endif
  }

  func showcaseSegmentedPicker() -> some View {
    #if os(watchOS)
    pickerStyle(.navigationLink)
    #else
    pickerStyle(.segmented)
    #endif
  }

  func showcaseSidebarPicker() -> some View {
    #if os(visionOS) || os(macOS)
    pickerStyle(.menu)
    #else
    showcaseSegmentedPicker()
    #endif
  }

  func showcaseConcentricContainer() -> some View {
    padding(.showcaseContainer)
      .background(.dsBackground.secondary, in: .rect(cornerRadius: .cornerRadiusXXL))
      .containerShape(.rect(cornerRadius: .cornerRadiusXXL))
  }
}

extension CGFloat {
  static var showcaseContainer: CGFloat {
    #if os(watchOS)
    .spacingXXS
    #else
    .spacingS
    #endif
  }
}
