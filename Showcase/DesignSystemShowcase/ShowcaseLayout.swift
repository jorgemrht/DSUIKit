import DSUIKit
import SwiftUI

struct LabelsShowcase: View {
  @ScaledMetric private var iconWidth = CGFloat.iconSizeM

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .labelsGroupLeadingIcon) {
        Label { Text(.labelsFavorites) } icon: { Image(systemSymbol: .star) }
          .labelStyle(.ds)
      }

      ShowcaseGroup(title: .labelsGroupTrailingIcon) {
        Label { Text(.labelsContinue) } icon: { Image(systemSymbol: .chevron) }
          .labelStyle(.ds(iconEdge: .trailing))
      }

      ShowcaseGroup(title: .labelsGroupCustomSpacing) {
        Label { Text(.labelsShare) } icon: { Image(systemSymbol: .share) }
          .labelStyle(.ds(iconEdge: .trailing, spacing: .spacingS))
      }

      ShowcaseGroup(title: .labelsGroupAlignmentFirstLine) {
        Label { Text(.labelsLongText) } icon: { Image(systemSymbol: .info) }
          .labelStyle(.ds)
      }

      ShowcaseGroup(title: .labelsGroupAlignmentCenter) {
        Label { Text(.labelsLongText) } icon: { Image(systemSymbol: .info).font(.title) }
          .labelStyle(.ds(alignment: .center))
      }

      ShowcaseGroup(title: .labelsGroupAlignmentTop) {
        Label { Text(.labelsLongText) } icon: { Image(systemSymbol: .info).font(.title) }
          .labelStyle(.ds(alignment: .top))
      }

      ShowcaseGroup(title: .labelsGroupIconTint) {
        Label { Text(.labelsWarning) } icon: { Image(systemSymbol: .warning) }
          .labelStyle(.ds(iconTint: .dsWarning))
        Label { Text(.labelsReady) } icon: { Image(systemSymbol: .checkmark) }
          .labelStyle(.ds(iconTint: .dsSuccess))
      }
      .labelReservedIconWidth(iconWidth)

      ShowcaseGroup(title: .labelsGroupStatus) {
        Label { Text(.labelsReady) } icon: { Image(systemSymbol: .success) }
          .labelStyle(.ds(status: .success))
        Label { Text(.labelsWarning) } icon: { Image(systemSymbol: .warning) }
          .labelStyle(.ds(status: .warning))
        Label { Text(.labelsError) } icon: { Image(systemSymbol: .offline) }
          .labelStyle(.ds(status: .error))
        Label { Text(.labelsInfo) } icon: { Image(systemSymbol: .info) }
          .labelStyle(.ds(status: .info))
      }
      .labelReservedIconWidth(iconWidth)

      ShowcaseGroup(title: .labelsGroupFigure) {
        LabeledContent {
          Text(128, format: .number)
        } label: {
          Text(.labelsFigureVisits)
        }
        .labeledContentStyle(.dsFigure)

        LabeledContent {
          Text(3, format: .number)
        } label: {
          Text(.labelsFigureDevices)
        }
        .labeledContentStyle(.dsFigure(systemSymbol: .devices))
      }

      ShowcaseGroup(title: .labelsGroupCardHeader) {
        VStack(alignment: .leading, spacing: .spacingXS) {
          LabeledContent {
            Text(3, format: .number)
          } label: {
            Label { Text(.labelsFigureDevices) } icon: { Image(systemSymbol: .devices) }
          }
          .labeledContentStyle(.dsCardHeader)

          Text(.labelsCardContent)
        }
        .dsCard(.bordered)
      }

      ShowcaseGroup(title: .labelsGroupFeatureRow) {
        DSFeatureRow(title: .labelsFeatureTitle, subtitle: .labelsFeatureDescription, systemSymbol: .star)
      }

      ShowcaseGroup(title: .labelsGroupAvatarRow) {
        Label {
          VStack(alignment: .leading, spacing: .spacingXXXS) {
            Text(.labelsAvatarName)
              .font(.headline)
            Text(.labelsAvatarDetail)
              .foregroundStyle(.dsLabel.secondary)
          }
        } icon: {
          Text(.labelsAvatarInitials)
            .font(.subheadline.weight(.bold))
            .modifier(AvatarSample())
            .accessibilityHidden(true)
        }
        .labelStyle(.ds(spacing: .spacingS, alignment: .center))

        Label {
          VStack(alignment: .leading, spacing: .spacingXXXS) {
            Text(.labelsSymbolTitle)
              .font(.headline)
            Text(.labelsSymbolDetail)
              .foregroundStyle(.dsLabel.secondary)
          }
        } icon: {
          Image(systemSymbol: .nobodyConnected)
            .font(.title3)
            .modifier(AvatarSample())
        }
        .labelStyle(.ds(spacing: .spacingS, alignment: .center))
      }
    }
  }
}

private struct AvatarSample: ViewModifier {
  #if os(tvOS)
  @ScaledMetric private var size = CGFloat.controlSizeXL
  #else
  @ScaledMetric private var size = CGFloat.iconSizeL
  #endif

  func body(content: Content) -> some View {
    content
      .frame(width: size, height: size)
      .background(.dsFill, in: .circle)
  }
}

struct SkeletonShowcase: View {
  @State private var isLoading = true
  @State private var isTinted = false
  @State private var notifications = true
  @State private var terms = true

  var body: some View {
    VStack(alignment: .leading, spacing: .spacingM) {
      ShowcaseGroup(title: .showcaseOptions) {
        Toggle(isOn: $isLoading) { Text(.skeletonLoading) }
          .toggleStyle(.dsSwitch)

        Toggle(isOn: $isTinted) { Text(.skeletonTinted) }
          .toggleStyle(.dsSwitch)
      }

      Divider()

      VStack(alignment: .leading, spacing: .spacingM) {
        ForEach(SkeletonItem.items(isLoading: isLoading).enumerated(), id: \.element.id) { index, item in
          row(item)
            .dsCard(SkeletonItem.variants[index % SkeletonItem.variants.count])
        }

        SkeletonNameField()

        Toggle(isOn: $notifications) { Text(.skeletonNotifications) }
          .toggleStyle(.dsSwitch)

        Toggle(isOn: $terms) { Text(.skeletonAcceptTerms) }
          .toggleStyle(.dsCheckbox)

        ProgressView(value: 0.6) { Text(.skeletonUploading) } currentValueLabel: { Text(0.6, format: .percent) }
          .progressViewStyle(.linear)
          .tint(.dsAccent)

        Label { Text(.skeletonContinue) } icon: { Image(systemSymbol: .chevron) }
          .labelStyle(.ds(iconEdge: .trailing))

        Button(.skeletonSaveChanges) {}
          .buttonStyle(.dsPrimary)
          .buttonSizing(.flexible)

        Button(role: .cancel) {}
          .buttonStyle(.dsSecondary)
          .buttonSizing(.flexible)
      }
      .dsSkeleton(isLoading, message: .loadingMessage, appearance: isTinted ? .tinted(.dsAccent) : .default)

      Spacer(minLength: .spacingS)
    }
    .padding(.horizontal, .spacingS)
    .padding(.top, .spacingS)
    .dsScreenScroll()
    .background(.dsBackground)
  }

  private func row(_ item: SkeletonItem) -> some View {
    HStack(spacing: .spacingS) {
      Image(systemSymbol: .star)
        .font(.title2)
      VStack(alignment: .leading, spacing: .spacingXXS) {
        Text(item.title)
          .font(.headline)
        Text(item.subtitle)
          .foregroundStyle(.dsLabel.secondary)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

private struct SkeletonNameField: View {
  @State private var name = ShowcaseSample.name

  var body: some View {
    TextField(.skeletonName, text: $name)
      .dsTextField(.bordered, title: .skeletonFullName, message: .skeletonProfileHint)
  }
}

private struct SkeletonItem: Identifiable {
  let id: Int
  let title: LocalizedStringResource
  let subtitle: LocalizedStringResource

  static let variants: [DSCardVariant] = [.background, .shadow, .bordered]

  static func items(isLoading: Bool) -> [Self] {
    isLoading ? placeholders : loaded
  }

  static let placeholders = (1 ... 7).map {
    Self(id: $0, title: .skeletonPlaceholderTitle, subtitle: .skeletonPlaceholderSubtitle)
  }

  static let loaded = [
    Self(id: 1, title: .skeletonMailboxInbox, subtitle: .skeletonMailboxInboxDetail(count: 12)),
    Self(id: 2, title: .skeletonMailboxDrafts, subtitle: .skeletonMailboxDraftsDetail(count: 3)),
    Self(id: 3, title: .skeletonMailboxSent, subtitle: .skeletonMailboxSentDetail),
    Self(id: 4, title: .skeletonMailboxArchive, subtitle: .skeletonMailboxArchiveDetail(count: 248)),
    Self(id: 5, title: .skeletonMailboxStarred, subtitle: .skeletonMailboxStarredDetail(count: 9)),
    Self(id: 6, title: .skeletonMailboxSpam, subtitle: .skeletonMailboxSpamDetail),
    Self(id: 7, title: .skeletonMailboxTrash, subtitle: .skeletonMailboxTrashDetail(days: 3))
  ]
}

struct DividersShowcase: View {
  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .dividersGroupHorizontal) {
        Text(.dividersAbove)
        DSDivider()
        Text(.dividersBelow)
      }

      ShowcaseGroup(title: .dividersGroupVertical) {
        HStack(spacing: .spacingS) {
          Text(.dividersLeading)
          DSDivider()
          Text(.dividersTrailing)
        }
        .fixedSize(horizontal: false, vertical: true)
      }

      ShowcaseGroup(title: .dividersGroupCustomColor) {
        DSDivider(color: .dsAccent)
      }
    }
  }
}

struct LoadMoreShowcase: View {
  @State private var count = 12
  @State private var isLoading = false
  @State private var hasFailed = false
  @State private var simulatesFailure = false

  private let pageSize = 8
  private let limit = 40

  var body: some View {
    List {
      Section {
        Toggle(isOn: $simulatesFailure) { Text(.loadMoreSimulateFailure) }
          .toggleStyle(.dsSwitch)
      } header: {
        Text(.showcaseOptions)
      }

      Section {
        ForEach(0 ..< count, id: \.self) { index in
          Text(.loadMoreRow(number: index + 1))
            .showcaseFocusStop()
        }

        if count < limit {
          DSLoadMoreRow(
            isLoading: isLoading,
            hasFailed: hasFailed,
            loadingTitle: .loadingMessage,
            retryButtonTitle: .loadMoreRetry
          ) {
            loadNextPage()
          }
        }
      } header: {
        Text(.showcaseExample)
      }
    }
    .dsListBackgroundColor(.dsBackground)
  }

  private func loadNextPage() {
    isLoading = true
    hasFailed = false
    Task {
      try? await Task.sleep(for: .seconds(1))
      if simulatesFailure {
        hasFailed = true
      } else {
        count = min(count + pageSize, limit)
      }
      isLoading = false
    }
  }
}

struct CornerStyleShowcase: View {
  @State private var selection = CornerStyleOption.inherited
  @State private var text = ""
  @State private var area = ""

  var body: some View {
    ShowcasePage {
      ShowcaseGroup(title: .showcaseOptions) {
        ShowcaseMenuPicker(title: .cornerStyleTitleStyle, selection: $selection) {
          ForEach(CornerStyleOption.allCases) { option in
            Text(option.title).tag(option)
          }
        }
      }

      ShowcaseGroup(title: .showcaseExample) {
        VStack(alignment: .leading, spacing: .spacingS) {
          Button(.cornerStylePrimary) {}
            .buttonStyle(.dsPrimary)
          #if os(macOS)
          TextField(.cornerStyleName, text: $text)
            .dsTextField(.bordered, title: .cornerStyleBordered)
          DSTextArea(.cornerStyleNotes, text: $area)
          #endif
          Text(.cornerStyleCard)
            .frame(maxWidth: .infinity, alignment: .leading)
            .dsCard(.bordered)
        }
        .dsCornerStyle(selection.style)
        .showcaseConcentricContainer()
      }
    }
  }
}

private enum CornerStyleOption: CaseIterable, Identifiable {
  case inherited
  case capsule
  case rounded
  case square
  case concentric

  var id: Self {
    self
  }

  var title: LocalizedStringResource {
    switch self {
    case .inherited: .cornerStyleDefault
    case .capsule: .cornerStyleCapsule
    case .rounded: .cornerStyleRounded
    case .square: .cornerStyleSquare
    case .concentric: .cornerStyleConcentric
    }
  }

  var style: DSCornerStyle? {
    switch self {
    case .inherited: nil
    case .capsule: .capsule
    case .rounded: .fixed(.cornerRadiusL)
    case .square: .fixed(.cornerRadiusNone)
    case .concentric: .concentric()
    }
  }
}

struct ScreenScrollShowcase: View {
  @State private var rows = 2

  var body: some View {
    VStack(spacing: .spacingS) {
      ShowcaseGroup(title: .showcaseOptions) {
        ShowcaseRow {
          Button(.screenScrollFewer) {
            rows = max(1, rows - 1)
          }
          .buttonStyle(.dsSecondary)
          Button(.screenScrollMore) {
            rows = min(30, rows + 1)
          }
          .buttonStyle(.dsSecondary)
          Text(.screenScrollRowCount(count: rows))
          Spacer(minLength: 0)
        }
      }

      Divider()

      Text(.screenScrollFold)
        .font(.caption)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dsCard(.bordered)
        .dsKeepsClearOfFold()

      ForEach(0 ..< rows, id: \.self) { index in
        Text(.screenScrollRow(number: index + 1))
          .frame(maxWidth: .infinity, alignment: .leading)
          .dsCard()
      }

      Spacer(minLength: .spacingS)

      Button(.screenScrollPinned) {}
        .buttonStyle(.dsPrimary)
        .buttonSizing(.flexible)
    }
    .padding(.horizontal, .spacingS)
    .padding(.top, .spacingS)
    #if os(macOS) || targetEnvironment(macCatalyst)
    .padding(.bottom, .spacingS)
    #endif
    .dsScreenScroll()
    .background(.dsBackground)
  }
}
