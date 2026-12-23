import SwiftUI

public struct DSFeatureRow: View {
  private let title: LocalizedStringResource
  private let subtitle: LocalizedStringResource
  private let systemSymbol: DSSystemSymbol

  public init(title: LocalizedStringResource, subtitle: LocalizedStringResource, systemSymbol: DSSystemSymbol) {
    self.title = title
    self.subtitle = subtitle
    self.systemSymbol = systemSymbol
  }

  public var body: some View {
    Label {
      VStack(alignment: .leading, spacing: .spacingXXXXS) {
        Text(title)
          .fontWeight(.semibold)
        Text(subtitle)
          .foregroundStyle(.dsLabel.secondary)
          .fixedSize(horizontal: false, vertical: true)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    } icon: {
      Image(systemSymbol: systemSymbol)
        .accessibilityHidden(true)
    }
    .labelStyle(DSFeatureLabelStyle())
    .accessibilityElement(children: .combine)
  }
}

struct DSFeatureLabelStyle: LabelStyle {
  func makeBody(configuration: Configuration) -> some View {
    DSFeatureLayout {
      configuration.icon
    } title: {
      configuration.title
    }
  }
}

private struct DSFeatureLayout<Icon: View, Title: View>: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize
  @Environment(\.fontResolutionContext) private var fontResolutionContext

  @ViewBuilder let icon: Icon
  @ViewBuilder let title: Title

  var body: some View {
    let column = DSFeatureIconColumn(fontSize: Font.title.resolve(in: fontResolutionContext).pointSize)
    let layout = isStacked
      ? AnyLayout(VStackLayout(alignment: .leading, spacing: .spacingXXS))
      : AnyLayout(HStackLayout(alignment: .top, spacing: column.spacing))

    layout {
      icon
        .font(.title)
        .foregroundStyle(.dsAccent)
        .frame(width: isStacked ? nil : column.width)
      title
    }
  }

  private var isStacked: Bool {
    #if os(watchOS)
    true
    #else
    dynamicTypeSize.isAccessibilitySize
    #endif
  }
}

struct DSFeatureIconColumn {
  let width: CGFloat
  let spacing: CGFloat

  init(fontSize: CGFloat) {
    width = max(.spacingXL, fontSize * 1.375)
    spacing = max(.spacingS, fontSize * 0.55)
  }
}
