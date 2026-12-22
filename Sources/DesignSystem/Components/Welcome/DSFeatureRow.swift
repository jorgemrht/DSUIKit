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
        .font(.title)
        .frame(width: .spacingXL)
        .accessibilityHidden(true)
    }
    .labelStyle(.ds(spacing: .spacingS, alignment: .top, iconTint: .dsAccent))
    .accessibilityElement(children: .combine)
  }
}
