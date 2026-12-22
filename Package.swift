// swift-tools-version:6.4
import PackageDescription

let package = Package(
  name: "DSUIKit",
  platforms: [
    .iOS(.v27),
    .macOS(.v27),
    .macCatalyst(.v27),
    .tvOS(.v27),
    .watchOS(.v27),
    .visionOS(.v27)
  ],
  products: [
    .library(
      name: "DSUIKit",
      targets: ["DSUIKit"]
    )
  ],
  targets: [
    .target(
      name: "DSUIKit",
      path: "Sources/DesignSystem",
      resources: [.process("Theme/Resources")]
    ),
    .testTarget(
      name: "DesignSystemTests",
      dependencies: ["DSUIKit"]
    )
  ]
)
