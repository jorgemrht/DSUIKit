import SwiftUI

#if !os(watchOS)

public enum DSQRCodeVariant: Sendable, CaseIterable {
  case square
  case rounded
}

public struct DSQRCode<Icon: View>: View {
  private let text: String
  private let label: LocalizedStringResource
  private let variant: DSQRCodeVariant
  private let icon: Icon

  @State private var matrix: DSQRMatrix?

  public init(
    _ text: String,
    label: LocalizedStringResource,
    variant: DSQRCodeVariant = .square,
    @ViewBuilder icon: () -> Icon
  ) {
    self.text = text
    self.label = label
    self.variant = variant
    self.icon = icon()
  }

  private var hasIcon: Bool {
    Icon.self != EmptyView.self
  }

  public var body: some View {
    ZStack {
      Color.white

      if let matrix {
        DSQRModules(matrix: matrix, variant: variant, leavesRoomForIcon: hasIcon)
          .fill(.black)

        if variant == .rounded {
          DSQRFinders(matrix: matrix)
            .fill(.black, style: FillStyle(eoFill: true))
        }

        if hasIcon {
          GeometryReader { proxy in
            let unit = matrix.unit(in: CGRect(origin: .zero, size: proxy.size))
            let side = DSQRMatrix.iconShare * CGFloat(matrix.side) * unit

            icon
              .frame(width: side, height: side)
              .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
          }
        }
      }
    }
    .aspectRatio(1, contentMode: .fit)
    .clipShape(.rect(cornerRadius: .cornerRadiusL))
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text(label))
    .accessibilityAddTraits(.isImage)
    .task(id: text) {
      matrix = await DSQRMatrix.generate(text, correction: hasIcon ? .high : .medium)
    }
  }
}

public extension DSQRCode where Icon == EmptyView {
  init(_ text: String, label: LocalizedStringResource, variant: DSQRCodeVariant = .square) {
    self.init(text, label: label, variant: variant) {
      EmptyView()
    }
  }
}

struct DSQRModules: Shape {
  let matrix: DSQRMatrix
  let variant: DSQRCodeVariant
  let leavesRoomForIcon: Bool

  func draws(row: Int, column: Int) -> Bool {
    guard matrix.isDark(row: row, column: column) else { return false }
    if variant == .rounded, matrix.isFinder(row: row, column: column) {
      return false
    }
    return !(leavesRoomForIcon && matrix.isUnderIcon(row: row, column: column))
  }

  func path(in rect: CGRect) -> Path {
    let unit = matrix.unit(in: rect)
    var path = Path()
    for row in 0 ..< matrix.side {
      for column in 0 ..< matrix.side where draws(row: row, column: column) {
        let module = matrix.frame(row: row, column: column, in: rect)
        switch variant {
        case .square:
          path.addRect(module)
        case .rounded:
          path.addRoundedRect(
            in: module.insetBy(dx: unit * 0.04, dy: unit * 0.04),
            cornerSize: CGSize(width: unit * 0.32, height: unit * 0.32),
            style: .continuous
          )
        }
      }
    }
    return path
  }
}

private struct DSQRFinders: Shape {
  let matrix: DSQRMatrix

  func path(in rect: CGRect) -> Path {
    let unit = matrix.unit(in: rect)
    var path = Path()
    for origin in matrix.finderOrigins {
      let outer = matrix.frame(row: origin.row, column: origin.column, span: DSQRMatrix.finderSide, in: rect)
      for (ring, corner) in [2.2, 1.4, 0.9].enumerated() {
        path.addRoundedRect(
          in: outer.insetBy(dx: CGFloat(ring) * unit, dy: CGFloat(ring) * unit),
          cornerSize: CGSize(width: corner * unit, height: corner * unit),
          style: .continuous
        )
      }
    }
    return path
  }
}

#if DEBUG
#Preview("QR codes") {
  DSThemePreview {
    HStack(spacing: .spacingM) {
      DSQRCode("https://apple.com", label: "Link to the website")
      DSQRCode("https://apple.com", label: "Link to the website", variant: .rounded) {
        Image(systemName: "star.fill")
          .resizable()
          .scaledToFit()
          .foregroundStyle(.black)
      }
    }
  }
}
#endif

#endif
