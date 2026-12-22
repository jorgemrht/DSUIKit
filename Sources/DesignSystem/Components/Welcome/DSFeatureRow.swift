import SwiftUI

public struct DSFeatureRow: View {
  private let title: LocalizedStringResource
  private let detail: LocalizedStringResource
  private let systemSymbol: DSSystemSymbol

  public init(title: LocalizedStringResource, detail: LocalizedStringResource, systemSymbol: DSSystemSymbol) {
    self.title = title
    self.detail = detail
    self.systemSymbol = systemSymbol
  }

  public var body: some View {
    Label {
      VStack(alignment: .leading, spacing: .spacingXXXXS) {
        Text(title)
          .fontWeight(.semibold)
        Text(detail)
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

/// Reserves a column for the icon that follows the size of its font, so the texts of several rows line up. With an
/// accessibility text size, and on the watch, the icon goes above the text, which then has the whole width.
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

/// `ScaledMetric` is not enough here: it scales a value from the default text size of each platform, and the default
/// `.title` is 28 points on iOS and 76 on tvOS.
struct DSFeatureIconColumn {
  let width: CGFloat
  /// A wide symbol, up to 2.2 times its font size, extends past the column on both sides without reaching the text.
  let spacing: CGFloat

  init(fontSize: CGFloat) {
    width = max(.spacingXL, fontSize * 1.375)
    spacing = max(.spacingS, fontSize * 0.55)
  }
}
