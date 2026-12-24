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
- [x] 42 color roles named the way SwiftUI names its styles, Apple's values by default, every one of them settable
- [x] One shape, one accent and one variant vocabulary shared by every component
- [x] Corner style, card and text field variants and appearances that a container can set once for everything below
- [x] Dynamic Type, Reduce Motion and VoiceOver aware
- [x] No third-party dependencies, no user-facing text of its own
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
| `dsPrimary`, `dsSecondary`, `dsTertiary` | Apple's `.borderedProminent`, `.bordered` and `.borderless`: the primary and the tertiary with the theme's tint, the secondary with Apple's gray background. On tvOS the primary also keeps Apple's gray plate until the theme sets an accent or you pass a tint | tint, corner style (not on `dsTertiary`); the `.destructive` role takes the error color unless you pass a tint, except on macOS for `dsSecondary` and on tvOS for the primary and the secondary, which keep Apple's look |
| `dsGlass`, `dsGlassProminent` | Apple's `.glass`, with its monochrome label, and `.glassProminent` with the theme's tint | tint, corner style; the `.destructive` role takes the error color unless you pass a tint |
| `dsIcon`, `DSIconButton`, `dsGlassIcon` | Icon-only circular button on the same native styles; for one that floats above content, use `.dsGlassIcon(hierarchy: .primary)` | hierarchy (primary, secondary, tertiary), tint |
| `ds` (`menuStyle`) | Apple's `.button` menu style with the look of a button hierarchy; not on watchOS, which has no `Menu` | hierarchy, tint |
| `DSCopyButton` | Button that confirms a copy for a moment | titles, symbols, action |
| `dsCard` (`buttonStyle`) | A card that is a button; Apple's `.card` on tvOS | variant, corner style, padding, appearance, border |

Every button is a SwiftUI `Button` with Apple's own style, so sizes, states, focus and hover are the system's on each platform: set them with `controlSize` and `buttonSizing`. On visionOS Apple's buttons keep the width of their label even with `.buttonSizing(.flexible)`, so these do too. With Show Borders on, a `dsIcon` or `DSIconButton` without a border, and the button of a field, draw a circle around their symbol, because the system draws none for a symbol alone. In an inactive window of the Mac, a label gives up the color of the theme wherever Apple takes the color of the button away. A `dsSecondary` with no tint of its own keeps the background Apple gives `.bordered`, and its label the color Apple gives it: the accent on iOS and iPadOS, the normal text color on macOS, tvOS and watchOS. On visionOS, where buttons are already glass, the glass styles use `.bordered` and `.borderedProminent`. Apple draws those two the same there and fills both with the tint, so only the primary and prominent styles take the accent on their own: the others keep the system's material, or the soft error background when they are destructive, unless you pass a tint. The label on a tint is black or white there, whichever contrasts more, unless the theme sets the `prominentLabel` of that tint; the other platforms do the same in Dark Mode with Increase Contrast on. Red text cannot be read over the glass of a window, so on visionOS a destructive `dsTertiary` keeps its text in the normal color and draws only its symbol in the error color, and a destructive `dsIcon` or `DSIconButton` without a border takes the soft error background. For a symbol alone use one of those two, not `dsTertiary` with `.labelStyle(.iconOnly)`, whose red symbol has little contrast on glass; a destructive `dsTertiary` with only a text has no red, so its words have to say what it does. The role stays in every case.

To make glass buttons that sit close together merge and morph, put them in Apple's `GlassEffectContainer(spacing:)`, with a spacing token such as `.spacingS`. visionOS does not have it.

### Inputs

| Component | What it is | Options |
| --- | --- | --- |
| `dsTextField`, `dsTextFieldVariant` | Apple's `.automatic`, `.plain` or `.bordered` text field style on a `TextField` or `SecureField`, with a title, a message and accessories around it | variant (automatic, plain, bordered), title, message, system symbol, accessory, state, error announcement, corner style (shows on macOS only), appearance |
| `DSTextFieldAccessory` | Trailing element of a field | clear button (while editing, or always; always on tvOS and watchOS), system symbol, button, text |
| `DSTextArea` | Multi-line input: a vertical `TextField` in Apple's `.bordered` style; not on tvOS or watchOS. It needs a title or a prompt, which is its name for VoiceOver | title, prompt, minimum lines, maximum length, character count, state, corner style (shows on macOS only), appearance |
| `dsSwitch`, `dsCheckbox` | Apple's `.switch`, and `.checkbox` on macOS. The switch keeps Apple's color on each platform, green on iOS, until the theme sets an `accent` or you pass a tint; the checkbox takes the theme's accent. The other platforms have no checkbox, so the package makes one with SF Symbols; it shows the on, off and mixed states | tint |

Field state is `normal` or `error`; the system draws the focus. An error is drawn in the error color with a symbol next to the message, or next to the title when there is no message, so it does not depend on color alone. On visionOS, where red text cannot be read over the glass of a window, only the symbol takes the error color. On tvOS and watchOS, where Apple's `.bordered` draws nothing, the `bordered` variant uses `.automatic`; Apple gives every field a background there, so the three variants look the same. On the watch, where they leave no room for the text, a field with a button does not draw its leading symbol. The corner style of a field is Apple's `textInputBorderShape(_:)`, which only macOS draws: a capsule or the system's rounded rectangle, which takes no radius, so `fixed` and `concentric` look the same. On the other platforms the system chooses the shape. On macOS, Return submits a `DSTextArea` and Option-Return adds a line, as in any native text field.

### Forms

| Component | What it is | Options |
| --- | --- | --- |
| `DSFormStyle` (`.ds`) | Apple's grouped form, with the system background unless the theme sets a grouped background | none |
| `dsForm` | Gives the fields below it the validation and, when it receives a focus binding, the focus and an optional keyboard toolbar (iOS only) | validation, focus, focus order, keyboard toolbar texts |
| `dsField` | Moves the focus to the next field on Return, or keeps it in the field when its value is invalid, and validates when the field changes or loses focus; Return on the last field submits only when no field is invalid; needs a `dsForm` with a focus binding | field, value, validator, submit action |
| `dsValidated`, `dsFieldMessage` | Validation and message for controls without focus, such as a picker; a form made only of these uses `dsForm(validation:)` | field, value, validator, result |
| `DSValidator`, `DSValidation`, `DSValidationResult` | The rule the app supplies and its result | message as a localized resource |
| `DSFormValidation` | Results of every field, held by the app | first invalid field, has errors, all valid |

`dsForm` follows the declaration order of the field enum for Return and for the keyboard toolbar. When the enum also has cases for controls that do not take focus, such as pickers, pass `order` with only the cases that do; otherwise Return on the last text field moves the focus to a control that has none. `DSFormValidation.firstInvalid` also follows declaration order, and `firstInvalid(in:)` takes the same `order`.

On the last field, Return does not call `onSubmit` while a field is invalid: it moves the focus to the first invalid field and VoiceOver reads its message. An invalid control that takes no focus, such as a picker, only has its message read.

When the app validates the form, as from its submit button, VoiceOver reads the message of the first invalid field too. `dsForm` does it for you: do not announce it again.

A text field of the watch does not take the focus from code, so there the form scrolls to the first invalid field each time you validate that field, as from its submit button, with or without a focus binding. Put `dsForm` on the `Form` itself.

On tvOS a button in a row of the form shows its focus with Apple's own row, so give it no style there: `.dsTertiary`, like Apple's `.borderless`, shows none.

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
| `DSBanner` | Message anchored to an edge; VoiceOver reads it when it appears and when its message changes | status (success, warning, error, info), system symbol, optional dismiss |
| `dsBanner` | The banner look for any view; on visionOS its color goes over Apple's `.bar` material until the theme sets a `background`, so it hides what scrolls below it | status |
| `dsLoading` | Blocks a view or a whole screen with a progress card; the indicator is Apple's gray one, or in the accent when the theme sets it (not on macOS) | optional message, shape of the veil |
| `dsLinear` (`progressViewStyle`) | Apple's `.linear` progress bar, which on the Mac keeps its color in an inactive window | tint |
| `dsSkeleton` | Turns the view into its own loading placeholder; VoiceOver finds only the message you pass, so pass one unless the screen already says that it is loading | message for VoiceOver, appearance |
| `dsAppUpdate`, `DSAppUpdateView` | Optional or forced app update prompt; a forced one stays until the app takes it away | texts, system symbol, actions |
| `DSFeedbackView` | Form to send feedback: a topic, a message, an optional email and a switch to include the device information; not on tvOS or watchOS | topics, texts, system symbols, device information on or off at first, send action |

The veil of `dsLoading` is a rectangle, which suits a screen. On a view with rounded corners pass its shape, as in Apple's `background(_:in:)`: `dsLoading(isLoading, in: .rect(cornerRadius: .cornerRadiusL))`.

Present `DSFeedbackView` in Apple's `sheet`; it brings its own navigation bar. The app sends the `DSFeedback` it receives in `onSend`: the form closes when that returns, and when it throws it shows an alert and keeps what the person wrote. The package does not read any device information. It only tells the app, in `includesDeviceInformation`, whether the person agrees to send it.

```swift
.sheet(isPresented: $isPresented) {
  DSFeedbackView(topics: topics, texts: texts, symbols: DSFeedbackSymbols(close: .close, send: .send)) { feedback in
    try await api.send(feedback)
  }
}
```

Apple's linear progress bar turns gray in an inactive window of the Mac, such as a panel that stays on screen while another app is active. When its color has a meaning, use `dsLinear`, which keeps it:

```swift
ProgressView(value: 0.9) { Text(.storage) }
  .progressViewStyle(.dsLinear(tint: .dsWarning))
```

With no tint of its own it takes the `tint(_:)` around it, which is the theme's `accent` when the theme sets one, and Apple's color when not. On macOS, and on Mac Catalyst with the Mac idiom, the package draws the bar, in `.dsFill.secondary` with an edge in `.dsFill.tertiary`, with the size, the labels and the accessibility of Apple's; everywhere else it is Apple's own. A progress with no known amount, or one that follows a range of dates, is always Apple's, so it does turn gray. The bar has no animation of its own.

For any other progress use Apple's styles, tinted with a role, such as `ProgressView(value: 0.6).progressViewStyle(.circular).tint(.dsAccent)`.

### Layout and content

| Component | What it is | Options |
| --- | --- | --- |
| `dsCard`, `dsCardVariant`, `dsCardAppearance` | Background that clips its content, for any view and platform | variant (background, shadow, bordered), corner style, padding (24 pt, or 12 pt on the watch), appearance, 1 pt border |
| `ds` (`groupBoxStyle`) | Apple's `GroupBox` with the look of `dsCard`; not on tvOS or watchOS | the options of `dsCard` |
| `ds` (`labelStyle`) | Label style for Apple's `Label` | icon edge (leading or trailing), spacing, vertical alignment (first line by default), icon tint or status |
| `dsFigure`, `dsCardHeader` (`labeledContentStyle`) | A large value with its caption; the header line of a card | system symbol on `dsFigure` |
| `DSMessageView` | A full screen with one message, such as a welcome, What's New or why the app asks for a permission: the title at the top, any view you pass in the middle and the buttons at the bottom, the main one first. The content scrolls only when it does not fit | header, content, footnote, actions, or `onClose` for a close button instead of actions (not on watchOS, where a sheet has its own), maximum width, for example for content in columns |
| `DSFeatureRow` | A symbol with a title and a subtitle, for the content of a `DSMessageView` or anywhere else | title, subtitle, system symbol |
| `DSQRCode` | QR code, black on white by default; not on watchOS | square, rounded or circular modules, corner variant, appearance (modules, corners, background), failure symbol, centre icon, corner icon |
| `dsDropZone` | Dashed area that accepts a drop, with a solid, thicker border while a drop is over it; not on tvOS or watchOS. Not everyone can drag, so offer another way next to it, such as Apple's `PasteButton` or a button that opens a file | type, enabled, corner style, padding |
| `DSDivider` | Apple's `Divider`, in the theme's separator color when the theme sets it | color (any shape style) |
| `DSLoadMoreRow` | Last row of a paginated list; after a failure it waits until the app clears it | loading state, failure state, load action |
| `dsScreenScroll` | Makes a screen scroll only when its content is taller than the screen | none |
| `dsPadding`, `dsListBackgroundColor`, `dsKeepsClearOfFold` | Padding by edge or by axis (for the same value on every edge, use Apple's `padding(_:)` with a token), list background and fold avoidance | tokens, shape style |
| `DSRemoteImage` | Apple's `AsyncImage` with a failure state, which it also reaches with no connection | content mode, failure symbol, accessibility label, URL session |
| `DSSystemSymbol` | Typed SF Symbol name | none |
| `dsAnimation` | `animation(_:value:)` that does not animate, or animates gently, while Reduce Motion is on | an Apple animation, such as `.snappy` or `.smooth`; an optional `reduced` animation; the value to watch |

A card with the `capsule` corner style is Apple's `Capsule` while it is low; as it grows, with several lines or with larger text, its corners stop growing at the radius its padding allows, so they do not cut the content. With a padding of zero it is always a `Capsule`, which clips what reaches its ends.

Use a `GroupBox` with `.groupBoxStyle(.ds)` for a group of related content, above all when it has a title. Use `dsCard` on tvOS and watchOS, which have no `GroupBox`, and to put a card behind a single view. Use `.buttonStyle(.dsCard)` when the whole card is a button. A group box takes the same variants, and `dsCardVariant(_:)` and `dsCardAppearance(_:)` reach it too. In a `DSCardAppearance`, `background` paints the `background` variant and `secondaryBackground` the `shadow` and `bordered` ones. SwiftUI does not pass the style on to a group box inside another: set it on the inner one as well:

```swift
GroupBox {
  Text(.agreement)
} label: {
  Text(.agreementTitle)
}
.groupBoxStyle(.ds(.bordered))
```

A status line, such as a warning or an OK inside a text, is a `Label` with `.labelStyle(.ds(status: .warning))`. `DSFeatureRow`, the symbol with a title and a subtitle under it, is a native `Label` whose title holds both texts. Its symbol goes above the texts with an accessibility text size and on the watch. A symbol wider than its column, such as `person.3.fill`, extends past it on both sides without reaching the text, so leave the row a margin. A row with other content is built the same way:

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

For a symbol, put `Image(systemSymbol:)` in the same frame and circle. On tvOS, where the text is larger, `controlSizeXL` leaves room for it.

`DSQRCode` takes its colors from `appearance`. The default is black on white, whatever the theme and in Dark Mode too. `.init(corners: Color("Brand"))` colors only the three corners, and without `corners` they follow `modules`. Keep dark modules and corners on a light background, with strong contrast: some readers do not read a light code on a dark background. Use colors with one value for light and dark: a role or a system color such as `.indigo` gets lighter in Dark Mode. To use roles, keep the code in light: `.environment(\.colorScheme, .light)`. Smart Invert leaves the code as it is. A code holds up to 2,331 bytes of text, or 1,273 with an icon, which needs a higher error correction; a longer text shows `failureSymbol`, or an empty space without one, and VoiceOver skips it.

Its three corners can be customized too. `cornerVariant` sets the shape of their frame, which otherwise follows the modules (rounded for circular ones), and `cornerIcon` puts any view in place of their center, in the corner color unless it sets its own:

```swift
extension DSSystemSymbol {
  static let heart = Self("heart.fill")
}

DSQRCode(link, accessibilityLabel: .sessionLink, variant: .circular, cornerVariant: .rounded) {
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

The theme has 42 roles and none is required: 32 start as Apple's own SwiftUI style or color (the soft backgrounds of the five color families as their base at 12 % in light and 24 % in dark), and the 10 that SwiftUI has no value for start with the package's 6 color sets: the three grouped backgrounds (UIKit's own on iOS, iPadOS and Mac Catalyst, which get lighter in a dark sheet), the opaque separator, the dimming layer, and one prominent label shared by the five families, white except in Dark Mode with Increase Contrast, where it is black. Without a theme the app looks like the system.

An app sets as much as it needs, at three levels: its brand (the app's `AccentColor`, or `accent`), its brand identity (also the soft background and labels of the accent, and the status colors), or a look of its own (backgrounds, labels, fills and separators). A role it leaves out keeps its default. As in Apple's own palette, there is one accent: pass a second brand color as `tint:`.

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

A role stored as a color goes straight into `tint(_:)`: `.tint(.dsAccent)`. Only the opaque separator needs its type: `.tint(DSSeparatorShapeStyle.dsSeparator.opaque)`. It is also a `Color` static, for APIs that take only colors: `.shadow(color: .dsShadow, radius: 4)`, `Color.dsErrorProminentLabel`. Do not write the static out in a tint, as in `.tint(Color.dsAccent)`: on macOS some controls then ignore the theme. The theme's values can be read back: `DSTheme.brand.colors.accent`.

The labels, placeholder, link, backgrounds, fills and `.dsSeparator` also take any shape style, through a method named like the role:

```swift
let colors = DSColorTheme(accent: Color("Brand"))
  .backgroundSecondary(Color("Brand").gradient)
  .separator(.fill.secondary)
```

A few things to know when you set colors:

- Give each color four values: light, dark, and an Increase Contrast version of both. An asset catalog color holds all four. For watchOS, which is always dark, it needs a value for Apple Watch: give it the dark one.
- Aim for a contrast of 4.5:1 in text up to 17 pt and 3:1 in larger or bold text. Some of Apple's defaults sit below that, such as white on the system green and orange, and the package keeps them.
- The base of a family also moves its soft `.background`, unless you set that one too.
- `tint(_:)` does not change `.dsAccent`: set `accent` in the theme, which also tints the system's controls. Do not add `.tint(.dsAccent)` above a whole app: with a theme that sets no accent it only takes away the color Apple gives a switch.
- On macOS, the accent color a person picks in System Settings replaces the app's `AccentColor`, unless they pick Multicolor.
- Apple's backgrounds get lighter in a dark sheet. A color of your own does not.

Every role and its values are in the [color palette](Documentation/Design.md).

### Tokens

| Token | Values |
| --- | --- |
| Spacing | `spacingXXXXS` to `spacingXXL` |
| Size | `controlSizeS` to `controlSizeXL`, starting at each platform's default control size (44 pt on iOS, iPadOS and watchOS, 28 pt on macOS, 66 pt on tvOS, 60 pt on visionOS); `iconSizeS`, `iconSizeM`, `iconSizeL` |
| Corner radius | `cornerRadiusNone` to `cornerRadiusXXL` |
| Corner style | `capsule`, `fixed(_:)`, `concentric(minimum:)` |
| Opacity | disabled control, pressed content |
| Shadow | `raised`, in the theme's `.dsShadow` color |

## Conventions

| Convention | How it works |
| --- | --- |
| Appearance | Buttons and toggles are Apple's controls and take a `tint`; progress is Apple's, with `tint(_:)`, and `dsLinear` takes a `tint` too. Cards, text fields and skeletons have `.default` and `.tinted(_:)`; `.tinted(_:)` takes a role such as `.dsSuccess` or any color, and the skeleton a `Color`. The QR code has only `.default`. Every color of an appearance is a shape style, so it can be a role, and `color` reads it back as a `Color` when it is one; `nil` leaves an optional part out. Pass them with a leading dot, never by naming the type. |
| Corner style | `dsCornerStyle(_:)` on a container changes the border shape of text buttons and cards below it and, on macOS but not on Mac Catalyst, of fields and text areas. A value passed to a component always wins. |
| Card variant | `dsCardVariant(_:)` on a container sets the variant of every `dsCard()` and `.ds` group box below it, and `dsCardAppearance(_:)` its appearance, such as `.grouped` on a grouped background. A value passed to the card or the style always wins. |
| Text field variant | `dsTextFieldVariant(_:)` on a container sets the variant of every `dsTextField()` below it. A variant passed to `dsTextField` always wins. |
| Texts and symbols | The package defines no text, and its only symbols are the ones of the checkbox and of an error in a field, and the defaults of `DSCopyButton`, which the app can replace. Every text the package takes is a `LocalizedStringResource`, never a `String` or a `LocalizedStringKey`, including the `Label`, `Button` and `Tab` initializers with a `DSSystemSymbol`. The app passes every text and every other `DSSystemSymbol`. |
| Accessibility | Controls Apple has are Apple's, with their accessibility. The few the package makes, such as the checkbox outside macOS or the bar of `dsLinear` on the Mac, keep the behavior of the control they stand for. The skeleton shimmer and `dsAnimation` follow Reduce Motion. |

## Example project

`Showcase/DesignSystemShowcase.xcodeproj` is an app that depends on this package and renders every component, with a light and dark switch and a switch between the default theme and a custom example theme. Open it in Xcode and run the `DesignSystemShowcase` scheme for iOS, macOS or visionOS. The `DesignSystemShowcaseTV` and `DesignSystemShowcaseWatch` schemes build the tvOS and watchOS versions.

Opening the package folder only shows the library scheme, which cannot be run.

## Tests

Unit tests use Swift Testing and cover tokens, theme resolution and component models. Most check which role paints each part of a component; others draw a view and compare it with Apple's, or measure its layout. What a platform draws its own way, such as the content of a card on iOS and tvOS, the fields of tvOS and watchOS or the buttons of visionOS, is only covered on its simulator, not on macOS.

```sh
xcodebuild test -scheme DSUIKit -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
xcodebuild test -scheme DSUIKit -destination 'platform=macOS'
```

## Contributing

Contributions are welcome. Read [CONTRIBUTING](CONTRIBUTING.md) before opening a pull request, and abide by the [Code of Conduct](CODE_OF_CONDUCT.md).

## License

DSUIKit is released under the Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE) for details.
