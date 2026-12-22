import DSUIKit
import SwiftUI

struct ColorRoleRow: View {
  let role: ColorRoleSample
  let theme: ShowcaseTheme

  var body: some View {
    HStack(spacing: .spacingS) {
      swatch(on: .dsBackground)
      swatch(on: .dsGroupedBackground)

      VStack(alignment: .leading, spacing: .spacingXXXXS) {
        Text(verbatim: role.path)
          .font(.body.monospaced())
          .lineLimit(1)
          .minimumScaleFactor(0.6)
          .foregroundStyle(.dsLabel)
        Text(role.detail(in: theme))
          .font(.caption)
          .foregroundStyle(.dsLabel.secondary)
      }
    }
  }

  private func swatch(on background: some ShapeStyle) -> some View {
    RoundedRectangle(cornerRadius: .cornerRadiusS)
      .fill(role.style)
      .frame(width: .controlSizeS, height: .controlSizeS)
      .padding(.spacingXXXS)
      .background(background, in: .rect(cornerRadius: .cornerRadiusS + .spacingXXXS))
      .overlay {
        RoundedRectangle(cornerRadius: .cornerRadiusS + .spacingXXXS).stroke(.dsSeparator)
      }
  }
}
