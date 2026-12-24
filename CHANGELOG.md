# Changelog

## Unreleased

### Added

- `.progressViewStyle(.dsLinear)`, with an optional `tint:`: Apple's `.linear` bar, which on the Mac keeps its color in an inactive window, where Apple's turns gray. A progress with no known amount, or one that follows a range of dates, is still Apple's.

## 3.0.0

Every entry compares with 2.2.0.

### Breaking

**Package**

- Requires version 27 of iOS, iPadOS, macOS, Mac Catalyst, tvOS, watchOS and visionOS (2.2.0 required 26), and Swift 6.4 with Xcode 27.1 or later.
- The package, product, module and repository are renamed from `JDesignSystem` to `DSUIKit`: `import JDesignSystem` becomes `import DSUIKit`.
- The `Jds` and `jds` prefixes are `DS` and `ds`.
- The package defines no text, and no symbol beyond the ones of the checkbox and of an error in a field, and the two default ones of `DSCopyButton`. Every text it takes is a `LocalizedStringResource` instead of a `String`.

**Buttons**

- The redrawn button styles are Apple's own, in one `DSButtonStyle`: `.dsPrimary` is `.borderedProminent`, `.dsSecondary` is `.bordered`, `.dsTertiary` is `.borderless`; `.dsIcon` is the same styles with a circular border shape, and `.dsGlassIcon` uses `.glass` and `.glassProminent`.
- `.JdsBordered` has no replacement of its own: use `.dsSecondary`.
- `size:`, `isFullWidth:`, `cornerRadius:`, `appearance:`, `shadow:`, `customSize:` and `customFont:` are removed, with `JdsButtonSize`, `JdsIconButtonSize`, `JdsFABButtonSize`, `JdsButtonAppearance`, `JdsButtonShadow` and `JdsButtonVisualState`. Use `controlSize`, `buttonSizing(.flexible)` and `cornerStyle:`; pressed and unavailable states are the system's.
- Icon buttons take `hierarchy:` instead of `prominence:`: `borderedProminent` is `.primary`, `bordered` is `.secondary` and `plain`, still the default, is `.tertiary`.
- `.JdsFAB` and `.JdsGlassFAB` are removed: use `.dsIcon(hierarchy: .primary)` and `.dsGlassIcon(hierarchy: .primary)`. They take `tint:` instead of `variant:`: `.primary` is `.dsAccent` (the default); for `.secondary` and `.tertiary`, pass a color of your own.
- `JdsIconButton(_:systemImage:…)` is `DSIconButton(_:systemSymbol:hierarchy:role:action:)`: the symbol is a `DSSystemSymbol`, and `isEnabled:` is `disabled(_:)`.

**Text fields**

- `TextFieldStyle` is replaced by a modifier: `.textFieldStyle(.JdsBorderedTextField(title:))` becomes `.dsTextField(.bordered, title:)`, on Apple's own `.automatic`, `.plain` or `.bordered` style.
- `presentation:` is the variant: `JdsTextFieldPresentation` is `DSTextFieldVariant` with `automatic` (the default), `plain` and `bordered`. `tinted` and `underlined` are removed.
- `symbol:` is `systemSymbol:`. In the accessory, `.systemImage` is `.systemSymbol`, `.button(title:symbol:action:)` takes `systemSymbol:`, and `.clear(_:)` needs `title:` and `systemSymbol:`. The clear button shows only while the field is being edited, unless you pass `whileEditing: false`; on tvOS and watchOS, where the text is edited on another screen, it shows whenever the field has text, as in 2.2.0. On watchOS a field with a button in its accessory does not draw its leading symbol, which left no room for the text.
- `cornerRadius:` is `cornerStyle:`, and it shows only on macOS, not on Mac Catalyst, as a capsule or the system's rounded rectangle: Apple's field has no radius to set, and the other platforms choose its shape.
- `JdsTextArea` is `DSTextArea`, a native vertical `TextField`: `placeholder:` is `prompt:` and `minHeight:` is `minLines:`. It needs a title or a prompt, which names it for VoiceOver. It is not available on tvOS or watchOS. On macOS, Return now submits it and Option-Return adds a line; in 2.2.0, Return added the line.
- VoiceOver no longer adds its own "Error:" text: pass `errorAnnouncement:`.
- `JdsTextFieldState.focused` is removed: the states are `normal` and `error`, and the system draws the focus.
- `JdsTextFieldAppearance.standard` is `DSTextFieldAppearance.default`. Its colors take any shape style; `prompt` is `accessory`, `label` is `title`, `helper` is `message`, `tint` is new, and the container and indicator colors are removed.

**Theme**

- The 29 Material 3 roles and their `Color` names (`dsPrimary`, `dsOnSurface`, …) are replaced by 42 roles named like Apple's own colors (`.dsLabel`, `.dsBackground`, `.dsFill`, `.dsSeparator` and their levels, and the families `.dsAccent` to `.dsInfo`). Apple has one accent and no inverse colors, so the secondary, tertiary and inverse roles of 2.2.0 have no replacement: pass a second brand color as `tint:`.
- Every role of `DSColorTheme` is optional; a role the app leaves out keeps Apple's value. On visionOS `.dsFill` and `.dsFill.secondary` start as Apple's tertiary fill, because the first two are white over glass and hide the white text.
- On watchOS, which is always dark, the default colors take their dark values; 2.2.0 drew the light ones.
- `designSystemTheme(_:)` is `dsTheme(_:)`.

**Other**

- Typography is removed: `JdsTypographyScale`, `jdsTypographyScale(_:)`, `font(size:weight:)` and `FontSize`.
- `JdsSystemSymbol` is `DSSystemSymbol`. It is not `ExpressibleByStringLiteral`, and its four symbols (`magnifyingglass`, `plus`, `xmark`, `xmarkCircleFill`) are removed: declare the ones the app uses.
- `jdsPadding` with edges or axes is `dsPadding`; with a single value it is removed: use Apple's `padding(_:)`. `JdsListBackgroundColor(_:)` is `dsListBackgroundColor(_:)` and takes any shape style.
- `controlSizeS` to `controlSizeXL` start at each platform's default control size: 44 pt on iOS, iPadOS and watchOS, 28 pt on macOS, 66 pt on tvOS and 60 pt on visionOS (2.2.0 used 44 pt everywhere).
- `JdsGlassButtonGroup` is removed: use Apple's `GlassEffectContainer(spacing:)`. visionOS does not have it, and the glass button styles use `.bordered` and `.borderedProminent` there.

### Added

**Buttons**

- `.dsGlass`, with Apple's monochrome label, and `.dsGlassProminent`.
- `tint:` on every button style. The destructive role takes the theme's error color, and a tint you pass wins over it. In an inactive window of the Mac, labels lose their color where Apple's do. With no tint, `.dsSecondary`, its icon and its menu keep Apple's gray background and the label Apple draws on each platform: in the accent on iOS and iPadOS, in the normal text color on macOS, tvOS and watchOS. There a destructive one looks as Apple's does, which on macOS is like any other. On tvOS `.dsPrimary` keeps Apple's gray plate too until the theme sets an accent. On visionOS, where Apple fills both `.bordered` and `.borderedProminent` with the tint, only the primary and prominent styles take the accent on their own, and the label on a tint is black or white by contrast unless the theme sets it.
- On visionOS a destructive `.dsTertiary` keeps its text in the normal color and draws its symbol in the error color, and a destructive tertiary `.dsIcon` takes the soft error background: Apple's red text cannot be read over glass.
- In Dark Mode with Increase Contrast on, the label of a prominent button or menu is black or white, whichever contrasts more with its color, because the system colors get lighter there. A `prominentLabel` the theme sets wins.
- `.menuStyle(.ds(_:tint:))`: a `Menu` with the look of a button hierarchy. Not on watchOS.
- With Show Borders on, a `.dsIcon` without a border and the button of a field draw a circle around their symbol.
- `DSCopyButton(_:copiedTitle:action:)`: confirms a copy for a moment and announces it.
- `.buttonStyle(.dsCard(_:))`: a card that is a button. On tvOS it is Apple's `.card`.

**Forms and controls**

- `dsForm`, `dsField`, `dsValidated`, `dsFieldMessage`, `DSValidator`, `DSValidation`, `DSFormValidation`, and `DSFormStyle` (`.ds`), Apple's grouped form. When Return is blocked by an invalid value, the focus stays in the field and VoiceOver reads the message; on the last field, Return moves the focus to the first invalid field instead of submitting. On the watch, where a text field does not take the focus from code, the form scrolls to the first invalid field when the app validates it. On every platform VoiceOver reads the message of that field then.
- An error in `dsTextField`, `DSTextArea` or `dsFieldMessage` adds a symbol in the error color, so it does not depend on color alone. On visionOS its text keeps the normal color, because red text cannot be read over glass.
- The button of a field lines up with the edge of the text, and an error symbol does not shorten the line between two rows of a form.
- `DSFormValidation.allValid(in:)`: true only when every field in the list has a valid result, so a form nobody has touched is not valid.
- `dsSwitch`: Apple's `.switch`. It keeps the color Apple gives it on each platform until the theme sets an `accent` or you pass `tint:`.
- `dsCheckbox` (Apple's `.checkbox` on macOS; the other platforms have none, so the package makes it with SF Symbols). The checkbox shows the mixed state of a `Toggle(sources:isOn:)`.

**Content and layout**

- `dsCard` with the variants `background`, `shadow` and `bordered`, `DSCardAppearance` (`background`, `secondaryBackground`, `border` and `shadow`; `default`, `grouped` and `tinted(_:)`) and a border; its margin is 24 pt, or 12 pt on watchOS, unless you pass `padding:`; `dsCardVariant(_:)` and `dsCardAppearance(_:)` for everything below a view. 2.2.0 had no card. A tall `capsule` card limits its corners to what its padding allows, so they do not cut the text. On visionOS the default `shadow` and `bordered` cards use Apple's regular material, so the glass of the window shows through.
- `.groupBoxStyle(.ds)`: Apple's `GroupBox` with the look of a card. Not on tvOS or watchOS.
- `.labelStyle(.ds)`, with icon edge, spacing, alignment, icon tint and `.ds(status:)`. The icon stays on the first line by default; pass `.center` when it stands for the whole text and `.top` when it is larger than the text.
- `.labeledContentStyle(.dsFigure)`, a large value with its caption, and `.dsCardHeader`.
- `DSMessageView`, a screen for a welcome, What's New or the reason for a permission: the title at the top, any view you pass in the middle and the buttons at the bottom. The content scrolls only when it does not fit, `maxWidth:` makes room for content in columns, and `onClose` puts a close button in place of the buttons. `onClose` is not on watchOS.
- `DSFeatureRow(title:subtitle:systemSymbol:)`, a row with a symbol, a title and a subtitle.
- `DSQRCode(_:accessibilityLabel:variant:cornerVariant:appearance:failureSymbol:icon:cornerIcon:)`, with square, rounded or circular modules, corners with their own frame and center, `DSQRCodeAppearance` for the colors of the modules, the corners and the background, and a symbol for a text too long for a code. Not on watchOS.
- `dsDropZone(for:isEnabled:action:)`, whose border turns solid and thicker while a drop is over it. Not on tvOS or watchOS.
- `DSDivider`, Apple's `Divider` with the theme's separator color when the theme sets it, or the color you pass.
- `DSRemoteImage`, `DSLoadMoreRow(isLoading:hasFailed:loadMore:)`, `dsScreenScroll()`, `dsKeepsClearOfFold()`.
- `dsCornerStyle(_:)` with `capsule`, `fixed(_:)` and `concentric(minimum:)`.
- `dsAnimation(_:reduced:value:)`, which follows Reduce Motion.
- `Label`, `Button` and `Tab` initializers with a `DSSystemSymbol`.

**Feedback**

- `DSBanner(_:status:systemSymbol:onDismiss:)`, which VoiceOver reads when it appears and when its message changes, and `dsBanner(_:)`, both with a `DSStatus` (`success`, `warning`, `error` or `info`), the type `.ds(status:)` of a label also takes; `dsLoading(_:message:in:)`, whose veil takes the shape you pass and whose indicator is Apple's gray one until the theme sets an `accent`, `dsSkeleton(_:message:appearance:)`, whose message is what VoiceOver finds while it loads, `DSAppUpdateView` and `dsAppUpdate(_:texts:systemSymbol:onUpdate:onDismiss:)`. The update button opens the URL of `DSAppUpdate` and then calls `onUpdate`; on a keyboard, Return presses it and Escape dismisses an optional update. On visionOS a banner sits on Apple's `.bar` material until the theme sets a `background`.
- `DSFeedbackView(topics:texts:symbols:includesDeviceInformation:onSend:)`: a form to send feedback, with a topic, a message, an optional email and a switch to include the device information, which the app collects. It asks before it discards what the person wrote, and keeps it when sending fails. Not on tvOS or watchOS.

**Theme and tokens**

- `dsTheme(_:)` also tints the system's controls with `accent` when the theme sets it, even if that accent is another role, and prominent buttons and menus draw the family's `prominentLabel` when the theme sets it.
- On a selected row the label roles take Apple's styles, so the text stays readable.
- Success, warning and info families; dimming and shadow roles; three levels of grouped background, `.dsGroupedBackground`, `.secondary` and `.tertiary`, which on iOS, iPadOS and Mac Catalyst are UIKit's own and get lighter inside a dark sheet; `Color` statics for the roles stored as colors.
- `iconSizeS`, the `raised` shadow and the `opacityDisabledControl` and `opacityPressedContent` tokens.

**Documentation and demo**

- `Documentation/Design.md`: the color palette, with every role and its values.
- A demo app for iOS, macOS, visionOS, tvOS and watchOS.
