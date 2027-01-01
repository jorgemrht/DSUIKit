# Theme and tokens

Components paint only with the roles of the theme. Without a theme the app looks like the system.

- [Use a role](#use-a-role)
- [Set a theme](#set-a-theme)
- [Which role to use](#which-role-to-use)
- [Tints and plain colors](#tints-and-plain-colors)
- [Gradients and other styles](#gradients-and-other-styles)
- [Before you set a color](#before-you-set-a-color)
- [Tokens](#tokens)

Every role and its values are in the [color palette](Design.md).

## Use a role

A role is named the way SwiftUI names its own styles, a group and below it a level, so `.dsFill.secondary` reads like `.fill.secondary`, and it works wherever SwiftUI takes a style:

```swift
Text(.subtitle)
  .foregroundStyle(.dsLabel.secondary)

RoundedRectangle(cornerRadius: .cornerRadiusM)
  .fill(.dsFill.tertiary)
```

## Set a theme

```swift
extension DSTheme {
  static let brand = DSTheme(colors: DSColorTheme(
    groupedBackground: Color(.canvas),
    accent: Color(.brand)
  ))
}

ContentView()
  .dsTheme(.brand)
```

The theme has 42 roles and none is required. A role you leave out keeps its default:

- 32 start as Apple's own SwiftUI style or color. The soft backgrounds of the five color families are their base at 12 % in light and 24 % in dark.
- The 10 that SwiftUI has no value for start with the package's 6 color sets: the three grouped backgrounds (UIKit's own on iOS, iPadOS and Mac Catalyst, which get lighter in a dark sheet), the opaque separator, the dimming layer, and one prominent label shared by the five families.

An app sets as much as it needs, at three levels:

1. **Its brand**: the app's `AccentColor`, or `accent`. Start here.
2. **Its brand identity**: also the soft background and labels of the accent, and the status colors.
3. **A look of its own**: backgrounds, labels, fills and separators.

Declare a theme once, as a `static let`, and never build it inside `body`: SwiftUI compares the theme in the environment field by field, and a theme built again on every update makes every view that reads it update too. Put `dsTheme` once, on the root view.

The theme's values can be read back: `DSTheme.brand.colors.accent`.

## Which role to use

| For | Role |
| --- | --- |
| Text and symbols, by importance | `.dsLabel`, `.dsLabel.secondary`, `.dsLabel.tertiary` (unavailable text) |
| A plain screen, content on it | `.dsBackground`, `.dsBackground.secondary` |
| A grouped screen, like Settings, and its blocks | `.dsGroupedBackground`, `.dsGroupedBackground.secondary` |
| The background of a control you compose | `.dsFill` to `.dsFill.quinary` |
| Lines and outlines | `.dsSeparator` |
| Brand, selection | `.dsAccent` |
| Meaning | `.dsError`, `.dsSuccess`, `.dsWarning`, `.dsInfo` |

The last two rows are families: text in `.dsError.label` goes on the soft `.dsError.background`, and text in `.dsError.prominentLabel` on a solid `.dsError`. A badge is a `Text` in `.dsAccent.label` on `.background(.dsAccent.background, in: .capsule)`.

`List`, `Form` and the bars already have their background, so set one only on a screen you compose.

## Tints and plain colors

- A role stored as a color goes straight into `tint(_:)`: `.tint(.dsAccent)`. Only the opaque separator needs its type: `.tint(DSSeparatorShapeStyle.dsSeparator.opaque)`.
- A role is also a `Color` static, for APIs that take only colors: `.shadow(color: .dsShadow, radius: 4)`, `Color.dsErrorProminentLabel`.
- Do not write the static out in a tint, as in `.tint(Color.dsAccent)`: on macOS some controls then ignore the theme.
- `tint(_:)` does not change `.dsAccent`: set `accent` in the theme, which also tints the system's controls. Do not add `.tint(.dsAccent)` above a whole app: with a theme that sets no accent it only takes away the color Apple gives a switch.
- As in Apple's own palette, there is one accent: pass a second brand color as `tint:`, as in `.dsPrimary(tint: Color(.second))`.

## Gradients and other styles

The labels, placeholder, link, backgrounds, fills and `.dsSeparator` also take any shape style, through a method named like the role:

```swift
let colors = DSColorTheme(accent: Color(.brand))
  .backgroundSecondary(Color(.brand).gradient)
  .separator(.fill.secondary)
```

## Before you set a color

- Give each color a light and a dark value, and the same two with Increase Contrast. An asset catalog color holds all of them. For watchOS, which is always dark, it needs a value for Apple Watch: give it the dark one.
- Name a color of the asset catalog with the symbol Xcode makes for it, `Color(.brand)`. In a Swift package, `Color("Brand")` looks in the app and draws nothing.
- The base of a family also moves its soft `.background`, unless you set that one too.
- The label of a primary button is white by default. If your accent is a light color, set `accentProminentLabel: .black`.
- On macOS, the accent color a person picks in System Settings replaces the app's `AccentColor`, unless they pick Multicolor.
- Apple's backgrounds get lighter in a dark sheet. A color of your own does not.

## Tokens

| Token | Values |
| --- | --- |
| Spacing | `spacingXXXXS` 2, `spacingXXXS` 4, `spacingXXS` 8, `spacingXS` 12, `spacingS` 16, `spacingM` 24, `spacingL` 32, `spacingXL` 40, `spacingXXL` 48 |
| Control size | `controlSizeS`, and `controlSizeM`, `controlSizeL` and `controlSizeXL`, which are 4, 12 and 24 pt larger. `controlSizeS` is each platform's default control size: 44 pt on iOS, iPadOS and watchOS, 28 pt on macOS, 66 pt on tvOS, 60 pt on visionOS |
| Icon size | `iconSizeS` 16, `iconSizeM` 24, `iconSizeL` 36 |
| Corner radius | `cornerRadiusNone` 0, `cornerRadiusXS` 4, `cornerRadiusS` 8, `cornerRadiusM` 12, `cornerRadiusL` 16, `cornerRadiusXL` 24, `cornerRadiusXXL` 32 |
| Corner style | `capsule`, `fixed(_:)`, `concentric(minimum:)` |
| Opacity | `opacityDisabledControl` 0.5, `opacityPressedContent` 0.7 |
| Shadow | `raised`, in the theme's `.dsShadow` color |

The library has no fonts of its own: use Apple's text styles, such as `.font(.headline)`.
