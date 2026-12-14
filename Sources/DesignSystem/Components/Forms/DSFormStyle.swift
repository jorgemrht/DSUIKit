import SwiftUI

public struct DSFormStyle: FormStyle {
  public init() {}

  public func makeBody(configuration: Configuration) -> some View {
    ScrollView {
      VStack(alignment: .leading, spacing: Self.sectionSpacing) {
        Group(sections: configuration.content) { sections in
          ForEach(sections) { section in
            DSFormSection(section: section)
          }
        }
      }
      .padding(.spacingS)
    }
    .dsSwipeActionsContainer()
    .tint(.dsAccent)
    .background(.dsGroupedBackground)
  }

  static let sectionAppearance = DSCardAppearance.grouped
  static let sectionSpacing: CGFloat = 20
  static let sectionCornerStyle = DSCornerStyle.fixed(26)
  static let rowInset: CGFloat = .spacingS

  static func headerFont(_ prominence: Prominence) -> Font {
    switch prominence {
    case .increased: .title3.weight(.semibold)
    default: .body.weight(.semibold)
    }
  }

  static func headerColor(_ prominence: Prominence) -> DSLabelShapeStyle {
    switch prominence {
    case .increased: .dsLabel
    default: .dsLabel.secondary
    }
  }
}

private struct DSFormSection: View {
  @Environment(\.dsCornerStyle) private var inheritedCornerStyle
  @Environment(\.headerProminence) private var headerProminence
  @Environment(\.dsCardAppearance) private var inheritedAppearance
  @ScaledMetric(relativeTo: .body) private var rowHeight: CGFloat = .fieldHeight

  let section: SectionConfiguration

  var body: some View {
    let prominence = section.containerValues.dsHeaderProminence ?? headerProminence

    VStack(alignment: .leading, spacing: .spacingXXS) {
      ForEach(subviews: section.header) { header in
        header
          .font(DSFormStyle.headerFont(prominence))
          .foregroundStyle(DSFormStyle.headerColor(prominence))
          .accessibilityAddTraits(.isHeader)
          .padding(.horizontal, DSFormStyle.rowInset)
      }

      let firstRowID = section.content.first?.id

      VStack(alignment: .leading, spacing: 0) {
        ForEach(section.content) { row in
          if row.id != firstRowID {
            DSDivider()
              .padding(.horizontal, DSFormStyle.rowInset)
          }

          row
            .environment(\.dsIsInFormRow, true)
            .padding(.horizontal, DSFormStyle.rowInset)
            .padding(.vertical, .spacingXXXS)
            .frame(maxWidth: .infinity, minHeight: rowHeight, alignment: .leading)
        }
      }
      .dsCard(
        cornerStyle: DSCornerStyle.resolved(
          nil,
          inherited: inheritedCornerStyle,
          default: DSFormStyle.sectionCornerStyle
        ),
        padding: 0,
        appearance: inheritedAppearance ?? DSFormStyle.sectionAppearance
      )

      section.footer
        .font(.footnote)
        .foregroundStyle(.dsLabel.secondary)
        .padding(.horizontal, DSFormStyle.rowInset)
    }
  }
}

public extension FormStyle where Self == DSFormStyle {
  static var ds: DSFormStyle {
    DSFormStyle()
  }
}

private extension View {
  @ViewBuilder
  func dsSwipeActionsContainer() -> some View {
    #if os(tvOS)
    self
    #else
    swipeActionsContainer()
    #endif
  }
}

extension EnvironmentValues {
  @Entry var dsIsInFormRow = false
}

extension ContainerValues {
  @Entry var dsHeaderProminence: Prominence?
}

public extension View {
  func dsHeaderProminence(_ prominence: Prominence) -> some View {
    containerValue(\.dsHeaderProminence, prominence)
  }
}
