import dsUIkit
import SwiftUI

struct ShowcaseCodeRow<Sample: View>: View {
  let code: String
  var detail: Text?
  @ViewBuilder let sample: Sample

  var body: some View {
    HStack(spacing: .spacingS) {
      sample
        .frame(minWidth: .controlSizeXL, alignment: .leading)

      VStack(alignment: .leading, spacing: .spacingXXXXS) {
        Text(verbatim: code)
          .font(.body.monospaced())
          .lineLimit(3)
          .minimumScaleFactor(0.5)
          .foregroundStyle(.dsLabel)
        if let detail {
          detail
            .font(.caption)
            .foregroundStyle(.dsLabel.secondary)
        }
      }
    }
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
