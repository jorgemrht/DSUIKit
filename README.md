# DSUIKit

A SwiftUI design system for Apple platforms: themed components, a color theme built on Apple's own color hierarchy, and tokens for spacing, size, shape and opacity. Every component follows Apple's own patterns (styles, modifiers and environment values), so it reads like SwiftUI.

![Designed for Swift 6.4 and later](https://img.shields.io/badge/Swift-6.4%2B-F05138?logo=swift&logoColor=white)
![Designed for iOS 27 and later](https://img.shields.io/badge/iOS-27%2B-27ae60)
![Designed for macOS 27 and later](https://img.shields.io/badge/macOS-27%2B-2980b9)
![Designed for tvOS 27 and later](https://img.shields.io/badge/tvOS-27%2B-8e44ad)
![Designed for visionOS 27 and later](https://img.shields.io/badge/visionOS-27%2B-e67e22)
![Designed for watchOS 27 and later](https://img.shields.io/badge/watchOS-27%2B-c0392b)
![Swift Package Manager](https://img.shields.io/badge/Swift_Package_Manager-compatible-orange)
![License Apache 2.0](https://img.shields.io/badge/license-Apache_2.0-green)
[![Contact @jorgemrht](https://img.shields.io/badge/Contact-@jorgemrht-95a5a6)](https://github.com/jorgemrht)

- [Features](#features)
- [Requirements](#requirements)
- [Installation](#installation)
- [Components](#components)
- [Theme and tokens](#theme-and-tokens)
- [Conventions](#conventions)
- [Example project](#example-project)
- [Tests](#tests)
- [Contributing](#contributing)
- [License](#license)

## Features

- [x] Buttons, glass buttons, text fields, toggles, progress, cards, banners, skeletons and more
- [x] 51 color roles named the way SwiftUI names its styles, Apple's values by default, every one of them settable
- [x] One shape, one accent and one variant vocabulary shared by every component
- [x] Corner style, card and text field variants and appearances that a container can set once for everything below
- [x] Dynamic Type, Reduce Motion and VoiceOver aware
- [x] No third-party dependencies, no UIKit or AppKit, no user-facing text of its own
- [x] A demo app that renders every component

## Requirements

| Platform | Minimum | Swift | Installation |
| --- | --- | --- | --- |
| iOS, iPadOS, Mac Catalyst | 27 | 6.4 (Xcode 27.1) | [Swift Package Manager](#installation) |
| macOS | 27 | 6.4 (Xcode 27.1) | [Swift Package Manager](#installation) |
| tvOS, watchOS, visionOS | 27 | 6.4 (Xcode 27.1) | [Swift Package Manager](#installation) |

The library targets version 27 of every platform it supports, and nothing in it is written for an older system. It is written in Swift 6.4, which is the toolchain that builds the package.

## Installation

In Xcode choose *File > Add Package Dependencies* and enter `https://github.com/jorgemrht/DSUIKit`. In a `Package.swift`, add the dependency and the product:

```swift
.package(url: "https://github.com/jorgemrht/DSUIKit", from: "3.0.0")
.product(name: "DSUIKit", package: "DSUIKit")
```

## Components

Every name uses the `DS` or `ds` prefix. Styles apply with the matching SwiftUI modifier, so they also reach every control below the view that sets them.

### Buttons

| Component | What it is | Options |
| --- | --- | --- |
| `dsPrimary`, `dsSecondary`, `dsTertiary` | Apple's `.borderedProminent`, `.bordered` and `.borderless` with the theme's tint | tint, corner style (not on `dsTertiary`); the `.destructive` role tints with the error color unless you pass a tint |
| `dsGlass`, `dsGlassProminent` | Apple's `.glass` and `.glassProminent` with the theme's tint | tint, corner style |
| `dsIcon`, `DSIconButton`, `dsGlassIcon` | Icon-only circular button on the same native styles | hierarchy (primary, secondary, tertiary), tint |
| `dsFAB`, `dsGlassFAB` | Floating action button: a prominent circular button | tint |
| `dsMenu` | A `Menu` with the look of a button hierarchy; not on watchOS | hierarchy, tint |
| `DSCopyButton` | Button that confirms a copy for a moment | titles, symbols, action |
| `dsCard` (`buttonStyle`) | A card that is a button; Apple's `.card` on tvOS | variant, corner style, padding, appearance, border |
| `DSGlassButtonGroup` | Groups glass buttons so they merge and morph | spacing |

Every button is a SwiftUI `Button` with Apple's own style, so sizes, states, focus and hover are the system's on each platform: set them with `controlSize` and `buttonSizing`. On visionOS, where buttons are already glass, the glass styles use `.bordered` and `.borderedProminent`, and `DSGlassButtonGroup` is not available. Apple draws those two the same there and fills both with the tint, so only the primary and prominent styles take the accent on their own: the others keep the system's material, or the soft error background when they are destructive, unless you pass a tint.

### Inputs

| Component | What it is | Options |
| --- | --- | --- |
| `dsTextField`, `dsTextFieldVariant` | Apple's `.automatic`, `.plain` or `.bordered` text field style on a `TextField` or `SecureField`, with a title, a message and accessories around it | variant (automatic, plain, bordered), title, message, system symbol, accessory, state, error announcement, corner style (shows on macOS only), appearance |
| `DSTextFieldAccessory` | Trailing element of a field | clear button (while editing, or always), system symbol, button, text |
| `DSTextArea` | Multi-line input: a vertical `TextField` in Apple's `.bordered` style; not on tvOS or watchOS | prompt, minimum lines, maximum length, character count, state, corner style (shows on macOS only), appearance |
| `dsSwitch`, `dsCheckbox` | Apple's `.switch`, and `.checkbox` on macOS. The switch keeps Apple's color on each platform, green on iOS, until the theme sets an `accent` or you pass a tint; the checkbox takes the theme's accent. The other platforms have no checkbox, so the package makes one with SF Symbols; it shows the on, off and mixed states | tint |

Field state is `normal` or `error`; the system draws the focus. On tvOS and watchOS, where Apple's `.bordered` draws nothing, the `bordered` variant uses `.automatic`; Apple gives every field a background there, so the three variants look the same. The corner style of a field is Apple's `textInputBorderShape(_:)`, which only macOS draws: a capsule or the system's rounded rectangle, which takes no radius, so `fixed` and `concentric` look the same. On the other platforms the system chooses the shape. On macOS, Return submits a `DSTextArea` and Option-Return adds a line, as in any native text field.

### Forms

| Component | What it is | Options |
| --- | --- | --- |
| `DSFormStyle` (`.ds`) | Apple's grouped form, with the system background unless the theme sets a grouped background | none |
| `dsForm` | Gives the fields below it the validation and, when it receives a focus binding, the focus and an optional keyboard toolbar (iOS only) | validation, focus, focus order, keyboard toolbar texts |
| `dsField` | Moves the focus to the next field on Return and validates when the field changes or loses focus; Return on the last field submits only when no field is invalid; needs a `dsForm` with a focus binding | field, value, validator, submit action |
| `dsValidated`, `dsFieldMessage` | Validation and message for controls without focus, such as a picker; a form made only of these uses `dsForm(validation:)` | field, value, validator, result |
| `DSValidator`, `DSValidation`, `DSValidationResult` | The rule the app supplies and its result | message as a localized resource |
| `DSFormValidation` | Results of every field, held by the app | first invalid field, has errors, all valid |

`dsForm` follows the declaration order of the field enum for Return and for the keyboard toolbar. When the enum also has cases for controls that do not take focus, such as pickers, pass `order` with only the cases that do; otherwise Return on the last text field moves the focus to a control that has none. `DSFormValidation.firstInvalid` also follows declaration order, and `firstInvalid(in:)` takes the same `order`.

On the last field, Return does not call `onSubmit` while a field is invalid: it moves the focus to the first invalid field and VoiceOver reads its message. An invalid control that takes no focus, such as a picker, only has its message read.

A field that has not been validated yet has no result, so it is neither valid nor invalid: `hasErrors` is `false` in an untouched form, and Return on the last field does call `onSubmit`. Validate every field before sending, from the submit button and from `onSubmit` alike, and check them with `allValid(in:)`, which is true only when every field in the list has a valid result. Pass only the fields that have a validator, because the others never have a result; an empty list is valid.

```swift
private func submit() {
  validation.validate(.name, value: name, using: nameRule)
  validation.validate(.email, value: email, using: emailRule)

  guard validation.allValid(in: [.name, .email]) else {
    focus = validation.firstInvalid
    return
  }
  send()
}
```

Apply `dsField`, `dsValidated` and `dsFieldMessage` to the control itself, not to a container, because the field context is inherited by everything below the view that sets it. A field whose enum type differs from the one given to `dsForm` does nothing: it stops in debug builds and logs a fault in release builds.

Validation rules come from the app. The library runs them and shows the result under the field. A `Picker` takes its message from `dsFieldMessage`, because SwiftUI does not allow a custom picker style.

### Feedback

| Component | What it is | Options |
| --- | --- | --- |
| `DSBanner` | Message anchored to an edge; VoiceOver reads it when it appears and when its message changes | variant (success, warning, error, info), system symbol, optional dismiss |
| `dsBanner` | The banner look for any view | variant |
| `dsCircular`, `dsLinear` | Apple's `.circular` and `.linear` with the theme's tint | tint |
| `dsLoading` | Blocks a screen with a progress card | optional message |
| `dsSkeleton` | Turns the view into its own loading placeholder | appearance |
| `dsAppUpdate`, `DSAppUpdateView` | Optional or forced app update prompt | texts, system symbol, actions |

### Layout and content

| Component | What it is | Options |
| --- | --- | --- |
| `dsCard`, `dsCardVariant`, `dsCardAppearance` | Surface that clips its content | variant (filled, elevated, bordered), corner style, padding, appearance, 1 pt border |
| `ds` (`labelStyle`) | Label style for Apple's `Label` | icon edge (leading or trailing), spacing, vertical alignment (first line by default), icon tint or status |
| `dsFigure`, `dsCardHeader` (`labeledContentStyle`) | A large value with its caption; the header line of a card | system symbol on `dsFigure` |
| `DSWelcomeView`, `DSFeatureRow` | Welcome or What's New screen | header, features, message, actions |
| `DSQRCode` | QR code, black on white by default; not on watchOS | square, rounded or circular modules, corner variant, appearance (modules, corners, background), failure symbol, centre icon, corner icon |
| `dsDropZone` | Dashed area that accepts a drop; not on tvOS or watchOS | type, enabled, corner style, padding |
| `DSDivider` | Divider in the theme separator role | color (any shape style) |
| `DSLoadMoreRow` | Last row of a paginated list; after a failure it waits until the app clears it | loading state, failure state, load action |
| `dsScreenScroll` | Makes a screen scroll only when its content is taller than the screen | none |
| `dsPadding`, `dsListBackgroundColor`, `dsKeepsClearOfFold` | Spacing, list background and fold avoidance | tokens, shape style |
| `DSRemoteImage` | Asynchronous image with a failure state | content mode, failure symbol, accessibility label |
| `DSSystemSymbol` | Typed SF Symbol name | none |
| `dsAnimation` | `animation(_:value:)` that does not animate, or animates gently, while Reduce Motion is on | an Apple animation, such as `.snappy` or `.smooth`; an optional `reduced` animation; the value to watch |

A status line, such as a warning or an OK inside a text, is a `Label` with `.labelStyle(.ds(status: .warning))`. `DSFeatureRow`, the symbol with a title and a description under it of a welcome screen, is a native `Label` whose title holds both texts. Its symbol goes above the texts with an accessibility text size and on the watch. A row with other content is built the same way:

```swift
Label {
  VStack(alignment: .leading) {
    Text(title).font(.headline)
    Text(description).foregroundStyle(.dsLabel.secondary)
  }
} icon: {
  Image(systemSymbol: symbol).font(.title)
}
.labelStyle(.ds(spacing: .spacingS, alignment: .top, iconTint: .dsAccent))
```

The icon stays on the first line by default, on either edge, as in the system's `Label`. When the text takes several lines, `alignment` moves it:

| Alignment | Use it for |
| --- | --- |
| `.firstTextBaseline` (default) | an icon the size of the text, which reads as part of the first line |
| `.center` | an icon that stands for the whole text, such as an avatar or a trailing checkmark or chevron |
| `.top` | an icon larger than the text, such as the symbol of a feature row |

Set the font on the `Label`, not only on its title: `Label { … } icon: { … }.labelStyle(.ds(iconEdge: .trailing)).font(.caption)`. The first line aligns the baselines, so an icon that keeps a larger font than the title sits higher than the text; with the same font it is centered on the capital letters. When the two fonts must differ, pass `.center`.

An avatar row, a person's initials or a symbol in a filled circle beside a name and a detail, is the same `Label`, as in Apple's `Label` page: the circle is part of the icon, drawn with `background(_:in:)`, and the label style only lays it out. There is no avatar type and no circle option on the style:

```swift
Label {
  VStack(alignment: .leading) {
    Text(name).font(.headline)
    Text(detail).foregroundStyle(.dsLabel.secondary)
  }
} icon: {
  Text(initials)
    .font(.subheadline.weight(.bold))
    .frame(width: .iconSizeL, height: .iconSizeL)
    .background(.dsFill, in: .circle)
    .accessibilityHidden(true)
}
.labelStyle(.ds(spacing: .spacingS))
```

For a symbol, put `Image(systemSymbol:)` in the same frame and circle.

`DSQRCode` takes its colors from `appearance`. The default is black on white, whatever the theme and in Dark Mode too. `.init(corners: Color("Brand"))` colors only the three corners, and without `corners` they follow `modules`. Keep dark modules and corners on a light background, with strong contrast: some readers do not read a light code on a dark background. Use colors with one value for light and dark: a role or a system color such as `.indigo` gets lighter in Dark Mode. Smart Invert leaves the code as it is. A code holds up to 2,331 bytes of text, or 1,273 with an icon, which needs a higher error correction; a longer text shows `failureSymbol`, or an empty space without one, and VoiceOver skips it.

Its three corners can be customized too. `cornerVariant` sets the shape of their frame, which otherwise follows the modules (rounded for circular ones), and `cornerIcon` puts any view in place of their center, in the corner color unless it sets its own:

```swift
extension DSSystemSymbol {
  static let heart = Self("heart.fill")
}

DSQRCode(link, label: .sessionLink, variant: .circular, cornerVariant: .rounded) {
  Image(.logo).resizable()
} cornerIcon: {
  Image(systemSymbol: .heart).resizable()
}
```

A reader finds the code by its corners: a dark frame, a light gap and a dark center. The package always draws the frame; make the corner icon solid, dark and resizable, so that it fills its space, and scan the result before shipping it.

`dsAnimation(_:reduced:value:)` reads `accessibilityReduceMotion`. While it is on, it passes `reduced` to `animation(_:value:)`: `nil` by default, so the view changes without moving, or a gentle Apple animation such as `.easeInOut` for a change that should still be seen, such as an opacity fade. The Accessibility guidelines ask to reduce motion, not every change: tighter springs and fades instead of movement. A movement stays a movement with any animation, so use `reduced` for changes that do not move, and change the transition itself to turn movement into a fade. The package adds no durations or curves of its own. It covers only that modifier: `withAnimation { }` is a function, not a view, and cannot read the environment, so code that animates with it reads `accessibilityReduceMotion` itself.

## Theme and tokens

### Colors

Components paint only with the roles of the theme. A role is named the way SwiftUI names its own styles, a group and below it a level, so `.dsFill.secondary` reads like `.fill.secondary`, and it works wherever SwiftUI takes a style:

```swift
Text(.subtitle)
  .foregroundStyle(.dsLabel.secondary)

RoundedRectangle(cornerRadius: .cornerRadiusM)
  .fill(.dsFill.tertiary)
```

The theme has 51 roles and none is required: 37 start as Apple's own SwiftUI style or color (the soft backgrounds of the seven color families as their base at 12 % in light and 24 % in dark), and the 14 that SwiftUI has no value for start with the package's 8 color sets: the two grouped backgrounds, the opaque separator, the three inverse roles, the dimming layer, and one prominent label shared by the seven families, white except in Dark Mode with Increase Contrast, where it is black. Without a theme the app looks like the system.

An app sets as much as it needs, at three levels: its brand (the app's `AccentColor`, or `accent`), its brand identity (the secondary and tertiary accents and the status colors), or a look of its own (backgrounds, labels, fills and separators). A role it leaves out keeps its default.

```swift
extension DSTheme {
  static let brand = DSTheme(colors: DSColorTheme(
    groupedBackground: Color("Canvas"),
    accent: Color("Brand")
  ))
}

ContentView()
  .dsTheme(.brand)
```

Declare a theme once, as a `static let`, and never build it inside `body`: SwiftUI compares the theme in the environment field by field, and a theme built again on every update makes every view that reads it update too.

A role stored as a color goes straight into `tint(_:)`: `.tint(.dsAccent)`. It is also a `Color` static, for APIs that take only colors: `.shadow(color: .dsShadow, radius: 4)`, `Color.dsErrorProminentLabel`. Do not write the static out in a tint, as in `.tint(Color.dsAccent)`: on macOS some controls then ignore the theme. The theme's values can be read back: `DSTheme.brand.colors.accent`.

The full guide, with every role, what each component uses, contrast and the two example themes, is in [Documentation/Theme.md](Documentation/Theme.md).

### Tokens

| Token | Values |
| --- | --- |
| Spacing | `spacingXXXXS` to `spacingXXL` |
| Size | `controlSizeS` to `controlSizeXL`, starting at each platform's default control size (44 pt on iOS, iPadOS and watchOS, 28 pt on macOS, 66 pt on tvOS, 60 pt on visionOS); `iconSizeS`, `iconSizeM`, `iconSizeL` |
| Corner radius | `cornerRadiusNone` to `cornerRadiusXXL` |
| Corner style | `capsule`, `fixed(_:)`, `concentric(minimum:)` |
| Opacity | disabled control, pressed content |
| Shadow | `raised`, `floating`, both in the theme's `.dsShadow` color |

## Conventions

| Convention | How it works |
| --- | --- |
| Appearance | Buttons, toggles and progress are Apple's controls and take a `tint`. Cards, text fields and skeletons have `.default` and `.tinted(_:)`; `.tinted(_:)` takes a role such as `.dsSuccess` or any color, and the skeleton a `Color`. The QR code has only `.default`. Every color of an appearance is a shape style, so it can be a role, and `color` reads it back as a `Color` when it is one; `nil` leaves an optional part out. Pass them with a leading dot, never by naming the type. |
| Corner style | `dsCornerStyle(_:)` on a container changes the border shape of text buttons and cards below it and, on macOS, of fields and text areas. A value passed to a component always wins. |
| Card variant | `dsCardVariant(_:)` on a container sets the variant of every `dsCard()` below it, and `dsCardAppearance(_:)` its appearance, such as `.grouped` on a grouped background. A value passed to `dsCard` always wins. |
| Text field variant | `dsTextFieldVariant(_:)` on a container sets the variant of every `dsTextField()` below it. A variant passed to `dsTextField` always wins. |
| Texts and symbols | The package defines no text, and its only symbols are the defaults of `DSCopyButton`, which the app can replace. Every text the package takes is a `LocalizedStringResource`, never a `String` or a `LocalizedStringKey`, including the `Label`, `Button` and `Tab` initializers with a `DSSystemSymbol`. The app passes every text and every other `DSSystemSymbol`. |
| Accessibility | Controls Apple has are Apple's, with their accessibility. The few the package makes, such as the checkbox outside macOS, keep the behavior of the control they stand for. The skeleton shimmer and `dsAnimation` follow Reduce Motion. |

## Example project

`Showcase/DesignSystemShowcase.xcodeproj` is an app that depends on this package and renders every component, with a light and dark switch and a switch between the default theme and a custom example theme. Open it in Xcode and run the `DesignSystemShowcase` scheme for iOS, macOS or visionOS. The `DesignSystemShowcaseTV` and `DesignSystemShowcaseWatch` schemes build the tvOS and watchOS versions.

Opening the package folder only shows the library scheme, which cannot be run.

## Tests

Unit tests use Swift Testing and cover tokens, theme resolution and component models. They check which role paints each part of a component, not resolved colors, and they do not render views.

```sh
xcodebuild test -scheme DSUIKit -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
xcodebuild test -scheme DSUIKit -destination 'platform=macOS'
```

## Contributing

Contributions are welcome. Read [CONTRIBUTING](CONTRIBUTING.md) before opening a pull request, and abide by the [Code of Conduct](CODE_OF_CONDUCT.md).

## License

DSUIKit is released under the Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE) for details.
