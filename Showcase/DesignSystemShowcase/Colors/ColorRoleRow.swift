import DSUIKit
import SwiftUI

struct ColorRoleRow: View {
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  let role: ColorRoleSample
  let theme: ShowcaseTheme

  var body: some View {
    ShowcaseRow {
      HStack(spacing: .spacingXXS) {
        swatch(on: .dsBackground)
        swatch(on: .dsGroupedBackground)
      }

      VStack(alignment: .leading, spacing: .spacingXXXXS) {
        ShowcaseCodeText(code: role.path)
          .font(.footnote.monospaced())
          #if !os(watchOS)
          .lineLimit(dynamicTypeSize.isAccessibilitySize ? 3 : 1)
          .minimumScaleFactor(0.8)
          #endif
          .foregroundStyle(.dsLabel)
        Text(role.detail(in: theme))
          .font(.caption)
          .foregroundStyle(.dsLabel.secondary)
      }
    }
    .showcaseFocusStop()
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
