// swift-tools-version:6.4
import PackageDescription

let package = Package(
  name: "dsUIkit",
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
      name: "dsUIkit",
      targets: ["dsUIkit"]
    )
  ],
  targets: [
    .target(
      name: "dsUIkit",
      path: "Sources/DesignSystem",
      resources: [.process("Theme/Resources")]
    ),
    .testTarget(
      name: "DesignSystemTests",
      dependencies: ["dsUIkit"],
      exclude: ["References"]
    )
  ]
)
