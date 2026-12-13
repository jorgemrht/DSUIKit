// swift-tools-version:6.4
import PackageDescription

let package = Package(
  name: "dsUIkit",
  platforms: [
    .iOS(.v26),
    .macOS(.v26),
    .macCatalyst(.v26),
    .tvOS(.v26),
    .watchOS(.v26),
    .visionOS(.v26)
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
