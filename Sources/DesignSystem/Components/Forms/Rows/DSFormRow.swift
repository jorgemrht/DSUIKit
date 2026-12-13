import SwiftUI

struct DSFormRow<Label: View, Trailing: View>: View {
  @Environment(\.isEnabled) private var isEnabled

  @ViewBuilder let label: Label
  @ViewBuilder let trailing: Trailing

  var body: some View {
    HStack(spacing: .spacingXS) {
      label
        .font(.body)
        .foregroundStyle(DSFormRowColors.label(isEnabled: isEnabled))

      Spacer(minLength: .spacingS)

      trailing
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

enum DSFormRowColors {
  static func label(isEnabled: Bool) -> DSLabelShapeStyle {
    isEnabled ? .dsLabel : .dsLabel.tertiary
  }

  static func value(isEnabled: Bool) -> DSLabelShapeStyle {
    isEnabled ? .dsLabel.secondary : .dsLabel.tertiary
  }
}
