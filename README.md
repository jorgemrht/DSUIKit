# DSUIKit

![DSUIKit: components, color roles and tokens](assets/dsuikit.jpg)

A SwiftUI design system for developers of native apps: themed components on Apple's own controls, color roles and design tokens, for iOS, macOS, tvOS, watchOS and visionOS.

[![Version 1.0.0](https://img.shields.io/badge/version-1.0.0-blue)](CHANGELOG.md)
[![Tests](https://github.com/jorgemrht/DSUIKit/actions/workflows/tests.yml/badge.svg)](https://github.com/jorgemrht/DSUIKit/actions/workflows/tests.yml)
![Swift 6.4 and later](https://img.shields.io/badge/Swift-6.4%2B-F05138?logo=swift&logoColor=white)
![iOS, macOS, tvOS, watchOS and visionOS 27 and later](https://img.shields.io/badge/iOS_|_macOS_|_tvOS_|_watchOS_|_visionOS-27%2B-2980b9)
![License Apache 2.0](https://img.shields.io/badge/license-Apache_2.0-27ae60)

```swift
import DSUIKit
import SwiftUI

struct SignInView: View {
  @State private var email = ""
  let signIn: () -> Void

  var body: some View {
    VStack(spacing: .spacingS) {
      TextField("Email", text: $email)
        .dsTextField(.bordered, title: "Email")
      Button("Sign in", action: signIn)
        .buttonStyle(.dsPrimary)
        .buttonSizing(.flexible)
    }
    .dsCard()
  }
}
```

## What it has

- [Buttons](Documentation/Components.md#buttons): primary, secondary, tertiary, glass, icon and copy, with a busy state
- [Inputs](Documentation/Components.md#inputs): text fields, text areas, switches and checkboxes
- [Forms](Documentation/Components.md#forms): validation, focus and a keyboard toolbar
- [Loading and feedback](Documentation/Components.md#loading-and-feedback): banners, skeletons, progress, pagination, app updates and a feedback form
- [Cards, labels and figures](Documentation/Components.md#cards-labels-and-figures): cards, group boxes, feature rows and dividers
- [Welcome, prompts and messages](Documentation/Components.md#welcome-prompts-and-messages): full screens for a welcome, a permission or What's New
- [Images and codes](Documentation/Components.md#images-and-codes): remote images and QR codes
- [Lists, sheets and layout](Documentation/Components.md#lists-sheets-and-layout): fitted sheets, drop zones and animations that follow Reduce Motion
- [Theme and tokens](Documentation/Theme.md): 42 color roles, spacing, sizes, corners and shadow, with every color in the [palette](Documentation/Design.md)

It has no third-party dependencies and no text of its own, and it works with Dynamic Type and VoiceOver.

## My other skills

Skills for coding agents. Each one covers a different part of the same app:

| | Skill | What it does |
| --- | --- | --- |
| <img src="assets/skills/native-app-designer.png" width="44" alt=""> | **[Native App Designer](https://github.com/jorgemrht/native-app-designer)** | Designs the app: every screen and state, with native components, before any code |
| <img src="assets/skills/apple-development.png" width="44" alt=""> | **[Apple Development](https://github.com/jorgemrht/jorgemrht-skills)** | Builds it: SwiftUI, concurrency, testing, accessibility, performance and App Store review |
| <img src="assets/skills/vapor-skills.png" width="44" alt=""> | **[Vapor Skills](https://github.com/jorgemrht/vapor-skills)** | Gives it a backend in Swift, with Vapor, PostgreSQL and an API contract |
| <img src="assets/skills/xcode-localizer.png" width="44" alt=""> | **[Xcode Localizer](https://github.com/jorgemrht/xcode-localizer)** | Translates it: String Catalogs in every language, a typed Swift API and a report of each change |
| <img src="assets/skills/macos-sparkle-updates.png" width="44" alt=""> | **[macOS Sparkle Updates](https://github.com/jorgemrht/macos-sparkle-updates)** | Updates it on the Mac: signed and notarized Sparkle 2 updates, outside the Mac App Store |

## Installation

DSUIKit needs version 27 of iOS, iPadOS, Mac Catalyst, macOS, tvOS, watchOS or visionOS, and Swift 6.4 (Xcode 27.1).

In Xcode choose *File > Add Package Dependencies* and enter `https://github.com/jorgemrht/DSUIKit`. In a `Package.swift`, add the dependency and the product:

```swift
.package(url: "https://github.com/jorgemrht/DSUIKit", from: "1.0.0")
.product(name: "DSUIKit", package: "DSUIKit")
```

## My other libraries

- **[Wiring](https://github.com/jorgemrht/swift-wiring)**: dependency injection for Swift apps
- **[Mocklens](https://github.com/jorgemrht/swift-mocklens)**: writes the mocks of your protocols for your tests
- **[Snapshots](https://github.com/jorgemrht/swift-snapshots)**: snapshot tests in Swift

## Example app

`Showcase/DesignSystemShowcase.xcodeproj` shows every component, in light and dark, with the default theme and a custom one. Run the `DesignSystemShowcase` scheme for iOS, macOS or visionOS, `DesignSystemShowcaseTV` for tvOS and `DesignSystemShowcaseWatch` for watchOS.

## Contributing

Read [CONTRIBUTING](CONTRIBUTING.md) before opening a pull request, and follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## License

Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
