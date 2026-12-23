import SwiftUI

#if !os(watchOS)

public enum DSQRCodeVariant: Sendable, CaseIterable {
  case square
  case rounded
  case circular
}

extension DSQRCodeVariant {
  var defaultCorner: Self {
    self == .square ? .square : .rounded
  }
}

public struct DSQRCode<Icon: View, CornerIcon: View>: View {
  private let text: String
  private let accessibilityLabel: LocalizedStringResource
  private let variant: DSQRCodeVariant
  private let cornerVariant: DSQRCodeVariant
  private let appearance: DSQRCodeAppearance
  private let failureSymbol: DSSystemSymbol?
  private let icon: Icon
  private let cornerIcon: CornerIcon

  public init(
    _ text: String,
    accessibilityLabel: LocalizedStringResource,
    variant: DSQRCodeVariant = .square,
    cornerVariant: DSQRCodeVariant? = nil,
    appearance: DSQRCodeAppearance = .default,
    failureSymbol: DSSystemSymbol? = nil,
    @ViewBuilder icon: () -> Icon = { EmptyView() },
    @ViewBuilder cornerIcon: () -> CornerIcon = { EmptyView() }
  ) {
    self.text = text
    self.accessibilityLabel = accessibilityLabel
    self.variant = variant
    self.cornerVariant = cornerVariant ?? variant.defaultCorner
    self.appearance = appearance
    self.failureSymbol = failureSymbol
    self.icon = icon()
    self.cornerIcon = cornerIcon()
  }

  private var hasIcon: Bool {
    Icon.self != EmptyView.self
  }

  private var hasCornerIcon: Bool {
    CornerIcon.self != EmptyView.self
  }

  public var body: some View {
    let matrix = DSQRCache.shared.matrix(for: text, correction: hasIcon ? .high : .medium)

    ZStack {
      if let matrix {
        code(matrix)
      } else {
        Color.clear

        if let failureSymbol {
          Image(systemSymbol: failureSymbol)
            .font(.largeTitle)
            .foregroundStyle(.dsLabel.secondary)
        }
      }
    }
    .aspectRatio(1, contentMode: .fit)
    .clipShape(.rect(cornerRadius: .cornerRadiusL))
    .accessibilityIgnoresInvertColors(matrix != nil)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text(accessibilityLabel))
    .accessibilityAddTraits(.isImage)
    .accessibilityHidden(matrix == nil)
  }

  @ViewBuilder
  private func code(_ matrix: DSQRMatrix) -> some View {
    Rectangle()
      .fill(appearance.background)

    DSQRModules(matrix: matrix, variant: variant, leavesRoomForIcon: hasIcon)
      .fill(appearance.modules)

    DSQRFinders(matrix: matrix, variant: cornerVariant, leavesRoomForIcon: hasCornerIcon)
      .fill(appearance.corners, style: FillStyle(eoFill: true))

    if hasCornerIcon {
      GeometryReader { proxy in
        let rect = CGRect(origin: .zero, size: proxy.size)

        ForEach(matrix.finderOrigins.indices, id: \.self) { index in
          let frame = matrix.finderCenter(at: matrix.finderOrigins[index], in: rect)

          cornerIcon
            .foregroundStyle(appearance.corners)
            .frame(width: frame.width, height: frame.height)
            .position(x: frame.midX, y: frame.midY)
        }
      }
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

struct DSQRModules: Shape {
  let matrix: DSQRMatrix
  let variant: DSQRCodeVariant
  let leavesRoomForIcon: Bool

  func draws(row: Int, column: Int) -> Bool {
    guard matrix.isDark(row: row, column: column), !matrix.isFinder(row: row, column: column) else { return false }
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
        case .circular:
          path.addEllipse(in: module.insetBy(dx: unit * 0.04, dy: unit * 0.04))
        }
      }
    }
    return path
  }
}

struct DSQRFinders: Shape {
  let matrix: DSQRMatrix
  let variant: DSQRCodeVariant
  let leavesRoomForIcon: Bool

  func path(in rect: CGRect) -> Path {
    let unit = matrix.unit(in: rect)
    let radii = leavesRoomForIcon ? [2.2, 1.4] : [2.2, 1.4, 0.9]
    var path = Path()
    for origin in matrix.finderOrigins {
      let outer = matrix.frame(row: origin.row, column: origin.column, span: DSQRMatrix.finderSide, in: rect)
      for (ring, radius) in radii.enumerated() {
        let frame = outer.insetBy(dx: CGFloat(ring) * unit, dy: CGFloat(ring) * unit)
        switch variant {
        case .square:
          path.addRect(frame)
        case .rounded:
          path.addRoundedRect(
            in: frame,
            cornerSize: CGSize(width: radius * unit, height: radius * unit),
            style: .continuous
          )
        case .circular:
          path.addEllipse(in: frame)
        }
      }
    }
    return path
  }
}

#if DEBUG
private extension DSSystemSymbol {
  static let failure = Self("qrcode")
  static let star = Self("star.fill")
  static let heart = Self("heart.fill")
}

#Preview("QR codes") {
  DSThemePreview {
    HStack(spacing: .spacingM) {
      DSQRCode("https://apple.com", accessibilityLabel: "Link to the website")
      DSQRCode("https://apple.com", accessibilityLabel: "Link to the website", variant: .rounded) {
        Image(systemSymbol: .star)
          .resizable()
          .scaledToFit()
          .foregroundStyle(.dsInfo)
      }
      .environment(\.colorScheme, .light)
      DSQRCode(
        "https://apple.com",
        accessibilityLabel: "Link to the website",
        appearance: .init(corners: .dsInfo)
      )
      .environment(\.colorScheme, .light)
      DSQRCode("https://apple.com", accessibilityLabel: "Link to the website", variant: .circular, cornerIcon: {
        Image(systemSymbol: .heart)
          .resizable()
      })
      DSQRCode(String(repeating: "a", count: 5000), accessibilityLabel: "Link to the website", failureSymbol: .failure)
    }
  }
}
#endif

#endif
