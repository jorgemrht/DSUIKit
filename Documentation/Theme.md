# The color theme

This guide explains how dsUIkit colors its components: the roles of the theme, where each role starts, how an app sets them, and which roles each component uses.

- [How color works on Apple platforms](#how-color-works-on-apple-platforms)
- [How the theme is organized](#how-the-theme-is-organized)
- [How the theme is built](#how-the-theme-is-built)
- [Defaults](#defaults)
- [Setting roles](#setting-roles)
- [How much to set](#how-much-to-set)
- [Contrast](#contrast)
- [Roles each component uses](#roles-each-component-uses)
- [Examples](#examples)
- [Details from Apple's UI kit](#details-from-apples-ui-kit)
- [The theme and Apple's UI kit](#the-theme-and-apples-ui-kit)
- [Sources](#sources)

## How color works on Apple platforms

An Apple app does not paint with "black" or "light gray". It says what a color is for (text, a background, a fill, a separator) and the system picks the value for the current context: light or dark appearance, Increase Contrast, the platform. The Human Interface Guidelines define these colors by purpose, not by look, and Apple's iOS 27 UI kit arranges them in groups with levels: Labels, Backgrounds, Backgrounds Grouped, Fills and Separators.

The package follows the same model. The theme is a set of named roles, and every component paints only with them.

## How the theme is organized

The theme mixes two ways of arranging color, both Apple's.

- **By hierarchy**, for the neutrals: a group and its levels of emphasis, as in the kit and in SwiftUI. The group itself is the strongest level, then `.secondary`, `.tertiary` and so on.
- **By function**, for the colors with a meaning: one color family for each meaning (the brand, an error, a success…), with the pieces a component needs to use it.

A role is written the way SwiftUI writes its own styles, so `.dsFill.secondary` reads like `.fill.secondary`, and it works wherever SwiftUI takes a style:

```swift
Text("Subtitle")
  .foregroundStyle(.dsLabel.secondary)

RoundedRectangle(cornerRadius: .cornerRadiusM)
  .fill(.dsFill.tertiary)
```

### Hierarchy: the neutrals (18 roles)

| Group | Roles | What for |
| --- | --- | --- |
| Label | `.dsLabel`, `.dsLabel.secondary`, `.dsLabel.tertiary`, `.dsLabel.quaternary` | Text and symbols: primary, secondary, unavailable, watermark |
| | `.dsPlaceholder`, `.dsLink` | The text of an empty field; text that works as a link |
| Background | `.dsBackground`, `.dsBackground.secondary`, `.dsBackground.tertiary` | A plain screen: its background, content grouped on it, content grouped inside that |
| Grouped background | `.dsGroupedBackground`, `.dsGroupedBackground.secondary` | A grouped screen, like Settings: its background and the blocks of rows on it |
| Fill | `.dsFill`, `.dsFill.secondary`, `.dsFill.tertiary`, `.dsFill.quaternary`, `.dsFill.quinary` | The backgrounds of controls, from the strongest to the faintest |
| Separator | `.dsSeparator`, `.dsSeparator.opaque` | Dividers and light outlines; the visible border of fields and bordered buttons |

### Function: the color families (28 roles)

Seven families, each with four pieces:

| Piece | What for | Example with `.dsError` |
| --- | --- | --- |
| The base, `.dsError` | The color itself | A red button |
| `.prominentLabel` | Text and symbols on a solid fill of the base | The white title of the red button |
| `.background` | A soft background of the color | The background of an error banner |
| `.label` | Text on that soft background | The text of the error banner |

| Family | Meaning |
| --- | --- |
| `.dsAccent` | The brand: primary actions, selection and focus |
| `.dsSecondaryAccent` | A second brand color |
| `.dsTertiaryAccent` | A third brand color |
| `.dsError` | Errors and destructive actions |
| `.dsSuccess` | Success, something completed |
| `.dsWarning` | Warnings |
| `.dsInfo` | Information |

### Special roles (5)

| Role | What for |
| --- | --- |
| `.dsInverseBackground` | A surface in the opposite appearance, such as a floating notice or a selected day |
| `.dsInverseLabel` | Text on the inverse background |
| `.dsInverseAccent` | Actions and links on the inverse background |
| `.dsDimming` | The layer behind an overlay or a loading state |
| `.dsShadow` | Shadows |

18 + 28 + 5 = 51 roles.

## How the theme is built

The theme's types follow the kit's structure: one type for each group, and a level is a property of its group, as in SwiftUI.

```
DSTheme                          what dsTheme(_:) puts in the environment
└── colors: DSColorTheme         the 51 roles and the value of each
    │
    │  Neutrals, by hierarchy (a group and its levels)
    ├── Label                    DSLabelShapeStyle              .dsLabel, .secondary … .quaternary
    ├── Background               DSBackgroundShapeStyle         .dsBackground, .secondary, .tertiary
    ├── Grouped background       DSGroupedBackgroundShapeStyle  .dsGroupedBackground, .secondary
    ├── Fill                     DSFillShapeStyle               .dsFill, .secondary … .quinary
    ├── Separator                DSSeparatorShapeStyle          .dsSeparator, .opaque
    │
    │  Families, by function (a color and its pieces)
    ├── Families                 DSColorFamilyShapeStyle        .dsAccent … .dsInfo, .background, .label, .prominentLabel
    │
    │  Roles outside a group
    ├── Text roles               DSThemeShapeStyle              .dsPlaceholder, .dsLink
    └── Color roles              DSThemeColorShapeStyle         .dsInverseBackground, .dsInverseLabel, .dsInverseAccent,
                                                                .dsDimming, .dsShadow, .dsSeparator.opaque
```

| Piece | What it is | What it implies |
| --- | --- | --- |
| `DSTheme` | The whole theme. Today it holds the colors. | One value an app declares once, as a `static let`, and installs with `dsTheme(_:)`. |
| `DSColorTheme` | The value of each of the 51 roles. Every role is optional in its initializer. | A role the app leaves out keeps its default (see [Defaults](#defaults)). Its values can be read back by name. |
| `dsTheme(_:)` and `dsTheme` | A modifier, and the environment value it sets. | The theme reaches every view below it. A screen or a single view can use its own theme. |
| The role styles (`DSLabelShapeStyle`…) | Shape styles, written like SwiftUI's: `.dsFill.secondary` reads like `.fill.secondary`. | A role holds no color. When SwiftUI draws it, it reads the theme from the environment and draws that theme's value for the role. A change of theme, appearance or contrast redraws it with no code. |
| A role's value | One of three kinds: an Apple style such as `.primary` or `.fill`, a `Color`, or any other shape style the app passes. | An Apple style adapts on its own: hierarchy, vibrancy over materials, sheets in Dark Mode. A `Color` is fixed for each appearance and works in APIs that take only colors. |
| Style roles (15) | The labels, the placeholder, the link, the backgrounds, the fills and `.dsSeparator`. They start as Apple's SwiftUI styles. | They take a `Color` or any shape style, such as a gradient. They have no `Color` static, because an Apple style is not a color. |
| Color roles (36) | The grouped backgrounds, the opaque separator, the 28 family roles, the inverse roles, the dimming layer and the shadow. | They are always a `Color`. Each one also has a `Color` static, such as `Color.dsAccent`, for `tint(_:)`, `Glass.tint(_:)` and `shadow(color:)`. |
| The package's color sets | 8 colors in the package's asset catalog, each with light, dark and Increase Contrast values. | The default of the 14 roles SwiftUI has no value for. An app replaces them by setting the role. |
| `DSAppearanceColor` | The type of every color of an Appearance (`DSButtonAppearance`, `DSToggleAppearance`…). | An Appearance takes a role or any shape style. The role is read when the component draws, so it follows the theme too. |

How a color reaches the screen: a component paints with a role, such as `.foregroundStyle(.dsLabel.secondary)`. When SwiftUI draws it, the role reads `dsTheme` from the environment and takes the value of `labelSecondary` in that theme. That value is `.secondary` by default, or what the app set. SwiftUI then resolves it for the current appearance, contrast and context.

## Defaults

No role is required. 37 roles start as Apple's own value, a SwiftUI style or a system color (the seven soft backgrounds are their family's base at 12 % in light and 24 % in dark), so an app that sets nothing looks like an Apple app. The 14 roles SwiftUI has no value for start with the package's 8 color sets, each with a light, a dark and an Increase Contrast version of both: the two grouped backgrounds, the opaque separator, the three inverse roles and the dimming layer, taken from Apple's iOS 27 UI kit, and one prominent label shared by the seven families.

| Role | Default |
| --- | --- |
| `.dsLabel`, `.secondary`, `.tertiary`, `.quaternary` | `.primary`, `.secondary`, `.tertiary`, `.quaternary` |
| `.dsPlaceholder` | `.placeholder` |
| `.dsLink` | `.link` |
| `.dsBackground`, `.secondary`, `.tertiary` | `.background`, `.background.secondary`, `.background.tertiary` |
| `.dsFill` … `.quinary` | `.fill` … `.fill.quinary` |
| `.dsSeparator` | `.separator` |
| `.dsAccent`, `.dsSecondaryAccent`, `.dsTertiaryAccent` | `Color.accentColor` |
| `.dsError`, `.dsSuccess`, `.dsWarning`, `.dsInfo` | `Color.red`, `Color.green`, `Color.orange`, `Color.blue` |
| `.background` of every family | The base at 12 % in light and 24 % in dark |
| `.label` of every family | `Color.primary` |
| `.prominentLabel` of every family | The package's prominent label: white, and black in Dark Mode with Increase Contrast |
| `.dsShadow` | SwiftUI's default shadow color, black at 33 % in linear sRGB |

The package's own values:

| Role | Light | Dark | Increase Contrast, light | Increase Contrast, dark |
| --- | --- | --- | --- | --- |
| `.dsGroupedBackground` | #F2F2F7 | #000000 | #EBEBF0 | #000000 |
| `.dsGroupedBackground.secondary` | #FFFFFF | #1C1C1E | #FFFFFF | #242426 |
| `.dsSeparator.opaque` | #C6C6C8 | #38383A | #8E8E93 | #7C7C80 |
| `.dsInverseBackground` | #000000 | #FFFFFF | #000000 | #FFFFFF |
| `.dsInverseLabel` | #FFFFFF | #000000 | #FFFFFF | #000000 |
| `.dsInverseAccent` | #0091FF | #1E6EF4 | #5CB8FF | #1E6EF4 |
| `.dsDimming` | black at 20 % | black at 48 % | black at 20 % | black at 48 % |
| `.prominentLabel` of every family | #FFFFFF | #FFFFFF | #FFFFFF | #000000 |

The prominent label turns black in Dark Mode with Increase Contrast, as the Human Interface Guidelines show for the label of the Done button, because the system colors get lighter there: white on the accent of Increase Contrast in Dark Mode, #85CAFF, measured 1.77:1 in the iOS 27.2 simulator, and black on it 11.89:1.

The accent starts as `Color.accentColor`, the AccentColor of the app's asset catalog. `tint(_:)` does not change it: set `accent` in the theme. On macOS the accent color the person picks in System Settings replaces it, unless they pick Multicolor. With the default theme the three accents are the same color, so the three FAB variants look alike until the app sets them.

## Setting roles

`DSColorTheme` takes any of the 51 roles as an optional `Color`; a role left out keeps its default. `dsTheme(_:)` installs the theme for the view tree below, so a whole app, one screen or one view can use its own theme.

```swift
extension DSTheme {
  static let brand = DSTheme(colors: DSColorTheme(
    label: Color("Ink"),
    groupedBackground: Color("Canvas"),
    accent: Color("Brand"),
    accentLabel: Color("BrandText")
  ))
}

ContentView()
  .dsTheme(.brand)
```

Declare each theme once, as a `static let` or another stored value, and pass that value to `dsTheme(_:)`. Do not build a theme inside `body`. SwiftUI compares a value in the environment field by field, and a color made again, such as `Color("Brand")`, or a style passed to a chained method, is a new reference every time, so a theme built on each update looks changed to every view that reads it, and they all update with it. The same theme value compares equal on every update.

A role can take another role, such as `.fill(.dsError)` or `accentBackground: .dsInfo`. A role that leads back to itself, directly, as `accent: .dsAccent`, or through another role, takes its default instead of looping.

The initializer's labels follow the role's path without the dots: `fillSecondary` sets `.dsFill.secondary`, `errorProminentLabel` sets `.dsError.prominentLabel`.

The 15 roles whose default is a SwiftUI style (the labels, placeholder, link, backgrounds, fills and `.dsSeparator`) also take any shape style through a method of the same name, such as a gradient or another SwiftUI style:

```swift
let colors = DSColorTheme(accent: Color("Brand"))
  .backgroundSecondary(Color("Brand").gradient)
  .separator(.fill.secondary)
```

The other 36 roles are stored as `Color`, because some of Apple's APIs take only a `Color`: `Glass.tint(_:)` for the glass buttons and `shadow(color:)` for shadows.

- Setting the base of a family, such as `accent`, also moves its soft `.background`, which is that color at 12 % in light and 24 % in dark, unless the app sets the background too.
- Each of those 36 roles is also a `Color` static, for an API that takes only colors: `.tint(.dsAccent)`, `.shadow(color: .dsShadow, radius: 4)`, `Glass.regular.tint(.dsSecondaryAccent)`. The name is the role's path without the dots: `Color.dsErrorProminentLabel` is `.dsError.prominentLabel`, `Color.dsSeparatorOpaque` is `.dsSeparator.opaque`. `Color(.dsAccent)` and `Color(.dsSeparator.opaque)` give the same color. The color follows the theme and the appearance.
- The theme's values can be read back by the same names as the initializer's labels: `theme.colors.accent` and `theme.colors.errorProminentLabel` are `Color`, and the 15 style roles, such as `theme.colors.labelSecondary`, are `AnyShapeStyle`.
- The levels that are theme roles are the ones in the tables above: `.dsLabel` `.secondary` to `.quaternary`, `.dsBackground` `.secondary` and `.tertiary`, `.dsGroupedBackground.secondary`, `.dsFill` `.secondary` to `.quinary` and `.dsSeparator.opaque`. Any other level still compiles, because every SwiftUI shape style has `.secondary` to `.quinary`, but it is SwiftUI's level, not a role: `.dsLabel.quinary`, `.dsBackground.quaternary`, `.dsSeparator.secondary` or `.dsAccent.secondary` take the role and SwiftUI lowers it as it lowers that level. It is not one of the 51 roles and an app cannot set it on its own.
- A level names a role, it does not step down from the one before: `.dsLabel.secondary.secondary` is `.dsLabel.secondary` again, not a third level. In generic code that only knows it has some `ShapeStyle`, `.secondary` is always SwiftUI's level.

`.dsLabel` starts as SwiftUI's hierarchical `.primary`, which takes the foreground style an ancestor sets, as Apple's own labels do. The `.label` piece of a family starts as `Color.primary`, a fixed color for text on the family's soft background, which does not take the ancestor's style.

Every Appearance (`DSButtonAppearance`, `DSToggleAppearance`, `DSTextFieldAppearance`, `DSProgressAppearance`, `DSCardAppearance`) takes roles or any shape style for each of its colors, and `.tinted(_:)` takes a role such as `.dsSuccess`. `DSSkeletonAppearance` keeps a `Color`, because it multiplies the view's colors.

- Each color of an Appearance is a `DSAppearanceColor`, a shape style the app can paint with, and its `color` is the `Color` it holds when it is a color or a role stored as a color, and `nil` when it is a SwiftUI style or another shape style.
- A part of a button that can be left out (its pressed label, background, border, unavailable background or unavailable border) takes an optional style, and `nil` leaves it out, as `tint(_:)` and `Glass.tint(_:)` do.
- What a component does by default because Apple's iOS 27 UI kit does it, and how to change it, is listed in [Details from Apple's UI kit](#details-from-apples-ui-kit).

## How much to set

| Level | What to set | Result |
| --- | --- | --- |
| **1. Your brand** | The app's `AccentColor`, or `accent` | Primary buttons, selection and focus in your color; everything else as Apple draws it |
| **2. Your brand identity** | Also `secondaryAccent` and `tertiaryAccent`, and the status colors if your brand has its own | Several brand colors, and errors, warnings and successes in your style |
| **3. A look of your own** | Also the neutrals: backgrounds, grouped backgrounds, labels, fills and separators | Backgrounds, text and controls entirely your own |
| **Rarely** | The inverse roles, `.dsDimming`, `.dsShadow`, `.dsLabel.quaternary`, `.dsFill.quinary`, `.dsLink` | Fine adjustments |

At level 3, remember that Apple's background styles adapt to their context on their own, such as a sheet or a popover in Dark Mode. A fixed color of your own does not.

## Contrast

Give every color you set four values: light, dark, and an Increase Contrast version of each, as the Human Interface Guidelines ask for custom colors. An asset catalog color set holds all four. Apple's styles already adapt.

The Accessibility guidelines give the minimums Accessibility Inspector checks: 4.5:1 for text up to 17 pt, and 3:1 for text of 18 pt or bold. The Dark Mode guidelines ask, for custom foreground and background colors, to strive for 7:1, especially in small text.

Some of Apple's defaults sit below those figures in some appearances, and the package keeps them because they are Apple's: white on the green and orange system colors, for example, or the secondary label on a white background. A brand that needs more sets its own `.prominentLabel` or label colors.

- White on the blue and red system colors is about 3.5:1 with Apple's own values: 3.52:1 on blue #0088FF and 3.57:1 on red #FF383C in light, 3.23:1 and 3.43:1 on #0091FF and #FF4245 in dark (the values of the Color guidelines' table, WCAG 2 formula). That meets the Accessibility guidelines' 3:1 for bold text and text of 18 pt or more, which is what a button title is, not the 4.5:1 for regular body text. With Increase Contrast the system values reach 4.57:1 and 4.56:1 in light; in dark they get lighter and the prominent label turns black.
- System controls apply their own extra contrast to a tint when Increase Contrast is on, as the Color guidelines describe for system colors: a picker tinted with the custom example theme's accent #E12E11 draws #B4250E in light with Increase Contrast, and one tinted #E8755E draws #FF947E in dark (measured in the iOS 27.2 simulator). The package's components draw the theme's color as given, so give every custom color its Increase Contrast versions.
- A status is never carried by color alone, as the Color guidelines ask: a banner shows its status color in the symbol (the hue Apple and the kit draw, such as the orange of a warning, not darkened), and the same status in the symbol's shape and in its text, so the symbol's contrast is not what tells the status apart.

## Roles each component uses

| Component | Roles |
| --- | --- |
| `dsPrimary` | `.dsAccent` with `.dsAccent.prominentLabel`; destructive: `.dsError` with `.dsError.prominentLabel` |
| `dsSecondary` | `.dsFill.tertiary` with `.dsAccent`; destructive: `.dsError.background` with `.dsError` |
| `dsBordered` | `.dsAccent` with a `.dsSeparator.opaque` border; destructive: `.dsError` with a `.dsError` border |
| `dsTertiary` | `.dsAccent`; destructive: `.dsError` |
| Unavailable text, icon and FAB buttons | `.dsLabel.tertiary` on `.dsFill.quaternary`; borders in `.dsSeparator` |
| Pressed buttons | Filled buttons: `.dsLabel` at 8 % over the fill; bordered and plain buttons: the label color at 10 %; text buttons dim their label to 70 % |
| Show Borders (accessibility) | `.dsSeparator.opaque` on buttons without a background or a border |
| `dsIcon`, `DSIconButton` | plain: `.dsLabel.secondary`; bordered: `.dsAccent` on `.dsFill.tertiary`; primary: `.dsAccent` with `.dsAccent.prominentLabel`; destructive: plain `.dsError`, bordered `.dsError` on `.dsError.background`, primary `.dsError` with `.dsError.prominentLabel` |
| `dsFAB` | `.background` with `.label` of `.dsAccent`, `.dsSecondaryAccent` or `.dsTertiaryAccent`, on `.dsBackground`; shadow in `.dsShadow` |
| `dsGlassIcon`, `dsGlassFAB` | plain: `.dsLabel`; bordered: `.dsAccent` on untinted glass; primary and FAB: glass tinted with `.dsAccent`, `.dsSecondaryAccent` or `.dsTertiaryAccent` and their `.prominentLabel`; destructive: plain and bordered `.dsError` on untinted glass, primary glass tinted with `.dsError` and `.dsError.prominentLabel`; unavailable: `.dsLabel.tertiary` on untinted glass |
| `dsSwitch`, `dsCheckbox` | on: `.dsAccent`; off: `.dsLabel.tertiary` (the checkbox draws its off frame in it); the switch's thumb and the checkbox's check mark `.dsAccent.prominentLabel`; label `.dsLabel`; unavailable: the whole control at 50 % in its enabled colors, or the unavailable colors the app sets drawn as given, and the label in `.dsLabel.tertiary` |
| `dsTextField`, `DSTextArea`, `dsFieldMessage` | text `.dsLabel`; placeholder of the text area `.dsPlaceholder`; title, message, symbol and accessories `.dsLabel.secondary`; tinted `.dsFill.tertiary`; bordered `.dsGroupedBackground.secondary`; line and border `.dsSeparator.opaque`; focus `.dsAccent`; error `.dsError`; unavailable `.dsLabel.tertiary`, `.dsFill.quaternary` and `.dsSeparator` |
| `DSBanner`, `dsBanner` | `.dsSuccess`, `.dsWarning`, `.dsError` or `.dsInfo`: `.background` on `.dsBackground`, the symbol in the color itself, text and close button in `.label` |
| `dsCard` | filled: `.dsBackground.secondary`, or `.dsGroupedBackground.secondary` with the `grouped` appearance; elevated: `.dsGroupedBackground.secondary` with `.dsShadow`; bordered: `.dsGroupedBackground.secondary` with `.dsSeparator` |
| `dsCircular`, `dsLinear` | indicator `.dsAccent`; track `.dsFill`; label `.dsLabel`; value `.dsLabel.secondary`; the indeterminate circular indicator (the spinner) and its label `.dsLabel.secondary` |
| `DSFormStyle`, `DSLabeledContentStyle` | `.dsGroupedBackground`; sections `.dsGroupedBackground.secondary` with rows divided by `.dsSeparator`; header, footer and value `.dsLabel.secondary` (a header with increased prominence `.dsLabel`); row label `.dsLabel`; disclosure symbol `.dsLabel.tertiary`; an unavailable row's label and value `.dsLabel.tertiary`; controls tinted with `.dsAccent` |
| `dsLoading` | `.dsDimming`; indicator `.dsLabel.secondary` on an elevated card |
| `DSDivider` | `.dsSeparator`, or the style you pass |
| `DSRemoteImage` | failure symbol `.dsLabel.secondary` |
| `DSAppUpdateView` | `.dsBackground`; symbol `.dsAccent`; its buttons as `dsPrimary` and `dsTertiary` |
| `DSLoadMoreRow` | as the `dsCircular` spinner: `.dsLabel.secondary` |
| `dsSkeleton` | no role: the view in grayscale, multiplied by the color you pass to `.tinted(_:)` |
| `dsListBackgroundColor` | the style you pass |

### Roles no component uses yet

40 roles are used by at least one component. These 11 are free for the app's own views:

- `.dsLabel.quaternary`
- `.dsLink`
- `.dsBackground.tertiary`
- `.dsFill.secondary`
- `.dsFill.quinary`
- `.dsSuccess.prominentLabel`
- `.dsWarning.prominentLabel`
- `.dsInfo.prominentLabel`
- `.dsInverseBackground`
- `.dsInverseLabel`
- `.dsInverseAccent`

## Examples

### The default theme

Nothing to set. Every component takes Apple's styles and colors, and the package's 8 color sets above.

```swift
ContentView()
```

### A custom example theme

The demo app and the previews also show a custom theme, to show how one looks. It is not part of the package's API. It sets 34 of the 51 roles: the brand, the four status colors, every label, background and fill level, the separators and the inverse roles. It leaves the soft backgrounds and labels it does not set to follow their base, and the dimming layer and the shadow at their defaults. Its Increase Contrast versions keep the same hue with the lightness moved until text reaches 7:1, a fill with white text 4.5:1, an unavailable label 4.5:1 and a separator 3:1.

| Role | Light | Dark | Increase Contrast, light | Increase Contrast, dark |
| --- | --- | --- | --- | --- |
| `accent` | #F05238 | #DD5D43 | #E12E11 | #E8755E |
| `accentBackground` | #FFB164 at 90 % | #23344A | #FFB164 at 90 % | #23344A |
| `accentLabel` | #801A1A | #FFFFFF | #6D1616 | #FFFFFF |
| `secondaryAccent` | #A268C1 | #A268C1 | #9A5BBC | #9A5BBC |
| `tertiaryAccent`, `link` | #384FEA | #1EC1FD | #263FE8 | #1EC1FD |
| `tertiaryAccentProminentLabel` | #FFFFFF | #051416 | #FFFFFF | #051416 |
| `error` | #C8102E | #F8778D | #B0102A | #F98B9D |
| `errorProminentLabel` | #FFFFFF | #051416 | #FFFFFF | #051416 |
| `label` | #051416 | #FFFFFF | #051416 | #FFFFFF |
| `labelSecondary` | #575757 | #C4C4C4 | #4D4D4D | #E0E0E0 |
| `background` | #FFFFFF | #000000 | #FFFFFF | #000000 |
| `backgroundSecondary` | #ECECEC | #384461 | #ECECEC | #384461 |
| `groupedBackground` | #F2F2F2 | #051423 | #F2F2F2 | #051423 |
| `groupedBackgroundSecondary` | #FFFFFF | #23344A | #FFFFFF | #23344A |
| `fillTertiary` | #F2F2F2 | #111727 | #F2F2F2 | #111727 |
| `separator` | #E2E2E2 | #384461 | #949494 | #4A5A80 |
| `separatorOpaque` | #979797 | #979797 | #767676 | #979797 |
| `labelTertiary`, `placeholder` | #8D8D8D | #727272 | #767676 | #757575 |
| `labelQuaternary` | #E4E4E4 | #384461 | #E4E4E4 | #384461 |
| `backgroundTertiary` | #FFFFFF | #505F83 | #FFFFFF | #505F83 |
| `fill` | #E2E2E2 | #172538 | #E2E2E2 | #172538 |
| `fillSecondary` | #E8E8E8 | #384461 | #E8E8E8 | #384461 |
| `fillQuaternary` | black at 5 % | #19344A at 50 % | black at 5 % | #19344A at 50 % |
| `success` | #0C9C0C | #0BF20B | #086808 | #0BF20B |
| `warning` | #78492A | #FFA14F | #78492A | #FFA14F |
| `info` | #047CB0 | #4EB0CC | #035E86 | #4EB0CC |
| `successProminentLabel`, `warningProminentLabel`, `infoProminentLabel` | #FFFFFF | #051416 | #FFFFFF | #051416 |
| `inverseBackground` | #051416 | #FFFFFF | #051416 | #FFFFFF |
| `inverseLabel` | #FFFFFF | #051416 | #FFFFFF | #051416 |
| `inverseAccent` | #1EC1FD | #384FEA | #1EC1FD | #384FEA |

Six values were adjusted after looking at the theme in the iOS simulator. Contrast ratios use the WCAG 2 formula.

The status colors are drawn as symbols, tints and fills, so in light they need 3:1 as graphics and get 7:1 with Increase Contrast: green #0C9C0C is 3.64:1 on white (#086808, 7.01:1), warning brown #78492A 7.54:1 and blue #047CB0 4.65:1 (#035E86, 7.12:1). In dark the three are light, so text on their fills is the theme's ink #051416: 12.27:1 on #0BF20B, 9.36:1 on #FFA14F and 7.52:1 on #4EB0CC. The inverse roles swap the theme's ink and white, with the link color of the opposite appearance as the inverse accent: #1EC1FD on #051416 is 9.03:1 and #384FEA on white 6.04:1. The tertiary label is the unavailable state, which has no contrast minimum; with Increase Contrast it reaches 4.5:1 on the plain background.

- **`error`**: the default `Color.red` sat too close to the orange-red accent #F05238 (CIELAB ΔE 13.5 against the system red #FF383C). The example uses a crimson, hue 350° against the accent's 8°: #C8102E in light (white on it 5.88:1, ΔE 19.9 from the accent) and #B0102A in Increase Contrast light (7.11:1). In dark the error text sits on the form sections #23344A, so it is a light crimson: #F8778D (4.82:1 on #23344A, 8.01:1 on black, CIEDE2000 17.6 from the accent #DD5D43) and #F98B9D with Increase Contrast (5.54:1 on #23344A, 9.21:1 on black, CIEDE2000 15.2 from the accent #E8755E, and lighter than it: 9.21:1 against 7.14:1 on black).
- **`errorProminentLabel`**: a red that reaches 4.5:1 on #23344A is too light for white text, at most 2.81:1 on it, so in dark the theme writes on the error fill in its text color #051416: 7.17:1 on #F8778D and 8.2:1 on #F98B9D. White stays in light.
- **`accent` with Increase Contrast in dark**: #D34426 was darker than the dark accent #DD5D43 and lowered the accent as text on black from 5.72:1 to 4.62:1. It is #E8755E, the same hue made lighter: 7.14:1 on black, and the prominent label, black there, 7.14:1 on it.
- **`tertiaryAccentProminentLabel`**: white on the dark cyan #1EC1FD is 2.08:1. In dark the label is the theme's text color #051416, 9.03:1; in light white stays, 6.04:1 on #384FEA and 7.10:1 on #263FE8.
- **`groupedBackground`**: #FAFAFA against the white rows was 1.04:1 and the sections did not separate. The light value is #F2F2F2, 1.12:1 against white, close to Apple's #F2F2F7.
- **`labelSecondary`**: #8D8D8D reached 3.32:1 on white and 2.81:1 on #ECECEC. In light it is #575757 (6.12:1 on #ECECEC, its weakest background, 7.23:1 on white); in dark #C4C4C4 (5.55:1 on #384461, its weakest background). With Increase Contrast: #4D4D4D (7.16:1 on #ECECEC) and #E0E0E0 (7.34:1 on #384461).

In an app these colors would live in its asset catalog, with the four appearances of each, and the theme would read them, declared once:

```swift
extension DSTheme {
  static let custom = DSTheme(colors: DSColorTheme(
    label: Color("Label"),
    labelSecondary: Color("SecondaryLabel"),
    link: Color("Link"),
    background: Color("Background"),
    backgroundSecondary: Color("SecondaryBackground"),
    groupedBackground: Color("GroupedBackground"),
    groupedBackgroundSecondary: Color("SecondaryGroupedBackground"),
    fillTertiary: Color("TertiaryFill"),
    separator: Color("Separator"),
    separatorOpaque: Color("OpaqueSeparator"),
    accent: Color("Accent"),
    accentBackground: Color("AccentBackground"),
    accentLabel: Color("AccentLabel"),
    secondaryAccent: Color("SecondaryAccent"),
    tertiaryAccent: Color("TertiaryAccent"),
    tertiaryAccentProminentLabel: Color("TertiaryAccentProminentLabel"),
    error: Color("Error"),
    errorProminentLabel: Color("ErrorProminentLabel")
  ))
}
```

## Details from Apple's UI kit

Where Apple's iOS 27 UI kit draws a component in a way the Human Interface Guidelines and Apple's API documentation leave open, the package does the same by default. Each detail is the default value of something the app can still set; none removes a property. Where Apple's documentation says otherwise, Apple's documentation wins, and the line says so.

- **Unavailable toggle**: when the app sets none of a toggle's six unavailable control colors (the five of the tracks, thumbs and outline, and `disabledCheckmark`), the unavailable switch or checkbox is drawn in its enabled colors, the ones the app passes, at 50 % (`opacityDisabledControl`) as one layer, as the kit does, so the thumb does not show the track through it. The system's own switch draws an unavailable track that is on in gray instead; the package follows the kit. An unavailable color the app sets is drawn exactly as given; the parts it leaves out are then drawn in their enabled color at 50 % each.
- **Switch shape**: `dsSwitch` draws a 64 × 28 pt capsule track with a 38 × 24 pt capsule thumb, 2 pt inside the track and the same size on and off; both grow with Dynamic Type. The row keeps the platform's minimum height.
- **Pressed switch**: while it is pressed, the thumb grows to 58 × 38 pt, centered on its place, and turns to Liquid Glass (`glassEffect` with `Glass.regular`), as the Materials guidelines describe for toggles. visionOS has no `glassEffect`, so there the thumb keeps its color and size.
- **Switch thumb color**: the kit draws the thumb white. The library paints it with the theme role for content on a fill, `.dsAccent.prominentLabel`, through the `onThumb` and `offThumb` defaults of `DSToggleAppearance.tinted(_:)`: white, and black in dark mode with Increase Contrast, where it reads better on the lighter track (11.9:1 on, 5.4:1 off). The system's own switch keeps a white thumb there. Pass other colors to the initializer to change it.
- **Check mark**: the checkbox draws its check mark in `checkmark`, `.dsAccent.prominentLabel` by default, which turns black in Dark Mode with Increase Contrast; pass `checkmark:` to `DSToggleAppearance` to change it. An unavailable checkbox draws it in `disabledCheckmark`, which the app can pass too.
- **Update screen**: `DSAppUpdateView` draws its symbol in `.dsAccent` and puts its buttons at the bottom, full width and large, the primary above the dismiss button, as the kit's empty states do. The title, the message and their layout stay the system's `ContentUnavailableView`. `dsAppUpdate` presents it with `fullScreenCover`, and on macOS, which has no full-screen cover, as a form-sized `sheet`; a required update cannot be dismissed with a gesture or the remote (`interactiveDismissDisabled`). The system presentation keeps focus, the keyboard and VoiceOver inside the screen.
- **Checkbox size**: `dsCheckbox` is a 22 pt square with a 1.5 pt border, the size and line of the kit's list selection control; both grow with Dynamic Type except the border. The square shape stays, because the checkbox is the macOS toggle style (Toggles guidelines).
- **Pressed filled buttons**: a button with a fill, such as `dsPrimary`, `dsSecondary`, the bordered icon buttons and the FABs, darkens by `.dsLabel` at 8 % (`opacityPressedFill`) when pressed: black in light, white in dark, the same on every brand color, as the kit's pressed fills. `pressedOverlay` and `pressedOverlayOpacity` still take any value.
- **Destructive icon buttons**: a `DSIconButton` or `dsIcon` button with the destructive role is red: plain `.dsError`, bordered `.dsError` on `.dsError.background`, primary `.dsError` with `.dsError.prominentLabel`. A destructive `dsGlassIcon` draws `.dsError` on untinted glass, or glass tinted with `.dsError` when primary. An `appearance` the app passes still wins.
- **Spinner color**: the indeterminate circular indicator is drawn in `spinner`, `.dsLabel.secondary` in `DSProgressAppearance.default`, while the determinate indicator keeps `indicator`, the accent. `.tinted(_:)` sets both to its color; pass `spinner:` to the initializer to set it alone.
- **Spinner label**: the label of the indeterminate circular indicator is drawn in `spinnerLabel`, `.dsLabel.secondary` by default, as the kit draws it, and `.tinted(_:)` leaves it secondary; pass `spinnerLabel:` to the initializer to change it. The other labels keep `label`.
- **Clear button**: the clear button of `dsTextField` shows only while its field is being edited and has text, as `UITextField.ViewMode.whileEditing`. `DSTextFieldAccessory.clear(_:title:systemSymbol:whileEditing:)` with `whileEditing: false` shows it whenever the field has text.
- **Capsule text area**: a `DSTextArea` with the `capsule` corner style rounds its corners to half the height of a one-line field (22 pt, growing with Dynamic Type), so the text and the cursor stay inside the shape; a capsule as tall as the area would cut them. One-line fields, buttons and cards keep a full capsule.
- **Form sections**: `DSFormStyle` rounds its sections to 26 pt and leaves 20 pt between them. A corner style set with `dsCornerStyle(_:)` still wins.
- **Swipe actions in forms**: `DSFormStyle` draws its rows in a scroll view, not a list, so `swipeActions` on a row of a `.ds` form works, because the form coordinates them with `swipeActionsContainer()`. tvOS has no swipe actions.
- **Focus and hover**: buttons, icon buttons, FABs and toggles show the system hover effect, shaped like the control, on iPadOS with a pointer, on visionOS and as the focus effect on tvOS; on macOS and watchOS the focus ring follows the same shape. A `plain` text field draws its focus line on tvOS, where nothing else would show where focus is.
- **Form rows**: each row is at least 52 pt high (44 pt plus 8, the height of a field in a row, growing with Dynamic Type), with 16 pt at the sides, and the rows of a section are divided by a 1 pt `.dsSeparator` line that starts at the row's text and stops 16 pt before the section's edge. A text button without a background or a border in a row, such as `dsTertiary`, drops its side padding, so its title lines up with the other rows' text, as in the kit and the system's `Form`; with Show Borders on it keeps its padding inside the outline. The Human Interface Guidelines and SwiftUI give no value for the side inset; the kit's 16 pt is used, where the system's `Form` leaves 20 pt.
- **Form header and footer**: the header is body semibold in `.dsLabel.secondary`, or title 3 semibold in `.dsLabel` when `headerProminence(.increased)` is set; the footer is footnote in `.dsLabel.secondary`. Both are inset 16 pt, in line with the rows' text. A `DSFormStyle` section can't read `headerProminence(_:)` set on the `Section` itself, because SwiftUI only passes that value into the header's own views: set it on the whole form, or use `dsHeaderProminence(_:)` on the section, a container value the style reads (Apple's `SectionConfiguration.containerValues`).
- **Unavailable form rows**: a row under `disabled(true)` draws its label and value in `.dsLabel.tertiary`, the label color the Human Interface Guidelines give for an unavailable item.
- **Disclosure symbol**: the symbol of `DSLabeledContentStyle(disclosure:)` is body semibold, 16 pt after the value, as the kit draws it; the system's is a little smaller.
- **Divider**: `DSDivider` is 1 pt thick, as the kit and the system's list separators are, where SwiftUI's `Divider` is one pixel. It follows its stack like `Divider`: horizontal in a vertical stack or alone, vertical in a horizontal stack.
- **Button sizes on iOS**: small, medium and large buttons are drawn 28, 34 and 50 pt high with 10, 12 and 20 pt at the sides, and an icon button is a circle of the same height. The hit region stays at least 44 × 44 pt, as the Buttons guidelines ask: it reaches around a smaller shape without taking space in the layout, so leave enough room between buttons that sit close together. `diameter` on an icon button keeps the size it is given. Other platforms keep their sizes, from the platform's default control size.
- **Button title**: a small button's title is subheadline (15 pt), and an icon button's symbol is subheadline, body and body; medium and large titles are body.
- **Symbol and title**: a button's symbol sits 4 pt from its title. Set `labelIconToTitleSpacing(_:)` above the button to change it.
- **Concentric buttons**: inside a button, SwiftUI draws a `ConcentricRectangle` with square corners and without its minimum radius (measured in the iOS 27.2 simulator, also with a plain SwiftUI `Button`), and `ButtonBorderShape` has no concentric shape. So a text button with `.concentric(minimum:)` is drawn with its minimum radius as a fixed radius; cards and fields keep the concentric shape.
- **Glass symbols**: `dsGlassIcon` and `dsGlassFAB` draw their symbol in medium weight.
- **Glass icon sizes on iOS**: a medium `dsGlassIcon` is a 44 pt circle with a body (17 pt) symbol, the kit's toolbar button. Small and large follow the kit's button heights, 34 and 50 pt, with subheadline and title 3 symbols, and the small one keeps a 44 pt hit region. Other platforms keep their sizes.
- **Secondary button**: `dsSecondary` is a gray fill with accent text, as the kit draws it; the system's `.bordered` button uses a soft tint of the accent instead.
- **Cards on a grouped background**: `dsCardAppearance(.grouped)` on a screen with `.dsGroupedBackground` fills every card below it with `.dsGroupedBackground.secondary`, as the kit draws grouped content. An appearance passed to `dsCard` still wins. `DSFormStyle` draws its sections with the grouped appearance unless `dsCardAppearance(_:)` sets another one above the form.

## The theme and Apple's UI kit

The theme follows the structure, the names and the values of Apple's iOS 27 UI kit. Its neutrals are the kit's groups and levels: Labels, Backgrounds, Backgrounds Grouped, Fills and Separators. Their defaults are Apple's own values, through SwiftUI's styles, and the kit's values for the 7 neutral and special roles SwiftUI has no style for. The prominent label of the families, the eighth color set, follows the Human Interface Guidelines instead: white, black in Dark Mode with Increase Contrast.

The theme also names what the kit draws without a name: the brand and status families with their pieces (the soft background, the label on it and the label on a solid fill), the inverse roles, the dimming layer and the shadow.

The kit shows each color in light and dark. In the package those are the appearances of each color in the asset catalog, plus the Increase Contrast version of both, which the kit does not show and the Human Interface Guidelines ask for.

Two things depend on the context and are checked on screen, not in the unit tests:

- Roles that keep Apple's styles take whatever the system draws in each context, the elevated backgrounds of a sheet in Dark Mode included. The package's grouped backgrounds are color sets, and a color set has no elevated variant, so `.dsGroupedBackground` stays black and `.dsGroupedBackground.secondary` stays #1C1C1E inside a sheet in Dark Mode, where Apple's own grouped backgrounds get lighter. A screen presented as a sheet in Dark Mode that should look elevated sets its own grouped backgrounds or uses `.dsBackground`.
- Vibrancy over materials and over glass. Apple's hierarchical styles, the defaults of `.dsLabel` and its levels, `.dsFill` and `.dsSeparator`, become vibrant over a material. A role that resolves to a fixed `Color`, such as a family, its pieces, the inverse roles or a label or fill the app sets to a color, is drawn as that color and is not vibrant.

## Sources

The theme follows Apple's Human Interface Guidelines and the color structure of Apple's official UI kits.

- Human Interface Guidelines: [Color](https://developer.apple.com/design/human-interface-guidelines/color), [Dark Mode](https://developer.apple.com/design/human-interface-guidelines/dark-mode), [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility), [Materials](https://developer.apple.com/design/human-interface-guidelines/materials) and [Branding](https://developer.apple.com/design/human-interface-guidelines/branding)
- [Apple Design Resources](https://developer.apple.com/design/resources/)
- [iOS 27 UI Kit for Sketch](https://www.sketch.com/s/04c24d8b-38fb-4afb-8836-36617e022f02)

Designers can use the kit's color styles with this mapping:

| Kit color | Role |
| --- | --- |
| Labels / Primary, Secondary, Tertiary, Quaternary | `.dsLabel`, `.dsLabel.secondary`, `.dsLabel.tertiary`, `.dsLabel.quaternary` |
| Backgrounds / Primary, Secondary, Tertiary | `.dsBackground`, `.dsBackground.secondary`, `.dsBackground.tertiary` |
| Backgrounds Grouped / Primary, Secondary | `.dsGroupedBackground`, `.dsGroupedBackground.secondary` |
| Fills / Primary, Secondary, Tertiary, Quaternary, Quinary | `.dsFill`, `.dsFill.secondary`, `.dsFill.tertiary`, `.dsFill.quaternary`, `.dsFill.quinary` |
| Separators / Non-Opaque, Opaque | `.dsSeparator`, `.dsSeparator.opaque` |
| System Colors / Red, Green, Orange, Blue | The defaults of `.dsError`, `.dsSuccess`, `.dsWarning`, `.dsInfo` |

The UI kits are Apple's, offered under Apple's license for making mock-ups. This guide links to them and copies none of their content.
