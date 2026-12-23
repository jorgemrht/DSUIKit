import DSUIKit
import SwiftUI

struct ShowcaseCodeRow<Sample: View>: View {
  let code: String
  var detail: Text?
  var font = Font.body
  @ViewBuilder let sample: Sample

  var body: some View {
    ShowcaseRow {
      sample
        .frame(minWidth: .showcaseSampleColumn, alignment: .leading)

      VStack(alignment: .leading, spacing: .spacingXXXXS) {
        Text(verbatim: code)
          .font(font.monospaced())
          #if !os(watchOS)
          .lineLimit(5)
          .minimumScaleFactor(0.5)
          #endif
          .foregroundStyle(.dsLabel)
        if let detail {
          detail
            .font(.caption)
            .foregroundStyle(.dsLabel.secondary)
        }
      }
    }
    .showcaseFocusStop()
  }
}

private extension CGFloat {
  static let showcaseSampleColumn = Swift.max(.controlSizeXL, .spacingL + .spacingM * 2)
}

struct ShowcaseRow<Content: View>: View {
  var spacing = CGFloat.spacingS
  @ViewBuilder let content: Content

  var body: some View {
    #if os(watchOS)
    VStack(alignment: .leading, spacing: .spacingXXS) {
      content
    }
    #else
    HStack(spacing: spacing) {
      content
    }
    #endif
  }
}

struct ShowcaseSwatch<Style: ShapeStyle>: View {
  let style: Style

  var body: some View {
    RoundedRectangle(cornerRadius: .cornerRadiusS)
      .fill(style)
      .stroke(.dsSeparator)
      .frame(width: .controlSizeS, height: .controlSizeS)
  }
}
