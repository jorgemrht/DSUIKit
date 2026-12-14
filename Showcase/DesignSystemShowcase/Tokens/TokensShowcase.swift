import dsUIkit
import SwiftUI

struct TokensShowcase: View {
  var body: some View {
    ShowcasePage {
      spacing
      cornerRadius
      controlSize
      iconSize
      opacity
      padding
    }
  }
}

private extension TokensShowcase {
  var spacing: some View {
    ShowcaseGroup(title: .tokensGroupSpacing) {
      ShowcaseCaption(.tokensSpacingCaption)
      ForEach(LengthTokenSample.spacing) { token in
        ShowcaseCodeRow(code: token.name, detail: Text(.tokensPoints(points: token.points))) {
          Rectangle()
            .fill(.dsAccent)
            .frame(width: token.value, height: .spacingXS)
        }
      }
    }
  }

  var cornerRadius: some View {
    ShowcaseGroup(title: .tokensGroupCornerRadius) {
      ForEach(LengthTokenSample.cornerRadius) { token in
        ShowcaseCodeRow(code: token.name, detail: Text(.tokensPoints(points: token.points))) {
          RoundedRectangle(cornerRadius: token.value)
            .fill(.dsAccent.background)
            .stroke(.dsAccent)
            .frame(width: .spacingXXL + .spacingM, height: .spacingXXL + .spacingM)
        }
      }
    }
  }

  var controlSize: some View {
    ShowcaseGroup(title: .tokensGroupControlSize) {
      ShowcaseCaption(.tokensControlSizeCaption)
      ForEach(LengthTokenSample.controlSize) { token in
        ShowcaseCodeRow(code: token.name, detail: Text(.tokensPoints(points: token.points))) {
          RoundedRectangle(cornerRadius: .cornerRadiusS)
            .fill(.dsAccent.background)
            .stroke(.dsAccent)
            .frame(width: token.value, height: token.value)
        }
      }
    }
  }

  var iconSize: some View {
    ShowcaseGroup(title: .tokensGroupIconSize) {
      ForEach(LengthTokenSample.iconSize) { token in
        ShowcaseCodeRow(code: token.name, detail: Text(.tokensPoints(points: token.points))) {
          Image(systemSymbol: .star)
            .resizable()
            .scaledToFit()
            .foregroundStyle(.dsAccent)
            .frame(width: token.value, height: token.value)
        }
      }
    }
  }

  var opacity: some View {
    ShowcaseGroup(title: .tokensGroupOpacity) {
      ShowcaseCaption(.tokensOpacityCaption)
      ForEach(OpacityTokenSample.all) { token in
        ShowcaseCodeRow(code: token.name, detail: Text(token.value, format: .percent)) {
          ShowcaseSwatch(style: Color.dsAccent.opacity(token.value))
        }
      }
    }
  }

  var padding: some View {
    ShowcaseGroup(title: .tokensGroupPadding) {
      ShowcaseCaption(.tokensPaddingCaption)

      ShowcaseCodeRow(code: ".dsPadding(.spacingS)", detail: Text(.tokensPaddingAllEdges)) {
        paddingBox(paddedContent.dsPadding(.spacingS))
      }

      ShowcaseCodeRow(
        code: ".dsPadding(top: .spacingXXS, leading: .spacingM, bottom: .spacingXXXS, trailing: .spacingXXXXS)",
        detail: Text(.tokensPaddingEachEdge)
      ) {
        paddingBox(
          paddedContent.dsPadding(top: .spacingXXS, leading: .spacingM, bottom: .spacingXXXS, trailing: .spacingXXXXS)
        )
      }

      ShowcaseCodeRow(
        code: ".dsPadding(vertical: .spacingXXS, horizontal: .spacingM)",
        detail: Text(.tokensPaddingAxes)
      ) {
        paddingBox(paddedContent.dsPadding(vertical: .spacingXXS, horizontal: .spacingM))
      }

      ShowcaseCodeRow(
        code: ".dsPadding(top: .spacingM, bottom: .spacingXXXS, horizontal: .spacingXS)",
        detail: Text(.tokensPaddingTopBottomHorizontal)
      ) {
        paddingBox(paddedContent.dsPadding(top: .spacingM, bottom: .spacingXXXS, horizontal: .spacingXS))
      }

      ShowcaseCodeRow(
        code: ".dsPadding(leading: .spacingM, trailing: .spacingXXXS, vertical: .spacingXS)",
        detail: Text(.tokensPaddingLeadingTrailingVertical)
      ) {
        paddingBox(paddedContent.dsPadding(leading: .spacingM, trailing: .spacingXXXS, vertical: .spacingXS))
      }
    }
  }

  var paddedContent: some View {
    RoundedRectangle(cornerRadius: .cornerRadiusXS)
      .fill(.dsAccent)
      .frame(width: .spacingL, height: .spacingL)
  }

  func paddingBox(_ content: some View) -> some View {
    content
      .background(.dsAccent.background, in: .rect(cornerRadius: .cornerRadiusS))
  }
}
