# Changelog

## 3.0.0

Every entry compares with 2.2.0.

### Breaking

**Package**

- Requires version 27 of iOS, iPadOS, macOS, Mac Catalyst, tvOS, watchOS and visionOS (2.2.0 required 26), and Swift 6.4 with Xcode 27.1 or later.
- The package, product, module and repository are renamed from `JDesignSystem` to `DSUIKit`: `import JDesignSystem` becomes `import DSUIKit`.
- The `Jds` and `jds` prefixes are `DS` and `ds`.
- The package defines no text, and no symbol beyond the two default ones of `DSCopyButton`. Every text it takes is a `LocalizedStringResource` instead of a `String`.

**Buttons**

- The redrawn button styles are Apple's own, in one `DSButtonStyle`: `.dsPrimary` is `.borderedProminent`, `.dsSecondary` is `.bordered`, `.dsTertiary` is `.borderless`; `.dsIcon` and `.dsFAB` are the same styles with a circular border shape, and `.dsGlassIcon` and `.dsGlassFAB` use `.glass` and `.glassProminent`.
- `.JdsBordered` has no replacement of its own: use `.dsSecondary`.
- `size:`, `isFullWidth:`, `cornerRadius:`, `appearance:`, `shadow:`, `customSize:` and `customFont:` are removed, with `JdsButtonSize`, `JdsIconButtonSize`, `JdsFABButtonSize`, `JdsButtonAppearance`, `JdsButtonShadow` and `JdsButtonVisualState`. Use `controlSize`, `buttonSizing(.flexible)` and `cornerStyle:`; pressed and unavailable states are the system's.
- Icon buttons take `hierarchy:` instead of `prominence:`: `borderedProminent` is `.primary`, `bordered` is `.secondary` and `plain`, still the default, is `.tertiary`.
- The floating button takes `tint:` instead of `variant:`: `.primary`, `.secondary` and `.tertiary` are `.dsAccent` (the default), `.dsSecondaryAccent` and `.dsTertiaryAccent`.
- `JdsIconButton(_:systemImage:…)` is `DSIconButton(_:systemSymbol:hierarchy:role:action:)`: the symbol is a `DSSystemSymbol`, and `isEnabled:` is `disabled(_:)`.

**Text fields**

- `TextFieldStyle` is replaced by a modifier: `.textFieldStyle(.JdsBorderedTextField(title:))` becomes `.dsTextField(.bordered, title:)`, on Apple's own `.automatic`, `.plain` or `.bordered` style.
- `presentation:` is the variant: `JdsTextFieldPresentation` is `DSTextFieldVariant` with `automatic` (the default), `plain` and `bordered`. `tinted` and `underlined` are removed.
- `symbol:` is `systemSymbol:`. In the accessory, `.systemImage` is `.systemSymbol`, `.button(title:symbol:action:)` takes `systemSymbol:`, and `.clear(_:)` needs `title:` and `systemSymbol:`.
- `cornerRadius:` is `cornerStyle:`, and it shows only on macOS, as a capsule or the system's rounded rectangle: Apple's field has no radius to set, and the other platforms choose its shape.
- `JdsTextArea` is `DSTextArea`, a native vertical `TextField`: `placeholder:` is `prompt:` and `minHeight:` is `minLines:`. It is not available on tvOS or watchOS. On macOS, Return now submits it and Option-Return adds a line; in 2.2.0, Return added the line.
- VoiceOver no longer adds its own "Error:" text: pass `errorAnnouncement:`.
- `JdsTextFieldState.focused` is removed: the states are `normal` and `error`, and the system draws the focus.
- `JdsTextFieldAppearance.standard` is `DSTextFieldAppearance.default`. Its colors take any shape style; `prompt` is `accessory`, `tint` is new, and the container and indicator colors are removed.

**Theme**

- The 29 Material 3 roles and their `Color` names (`dsPrimary`, `dsOnSurface`, …) are replaced by 51 roles named like Apple's iOS 27 UI Kit (`.dsLabel`, `.dsBackground`, `.dsFill`, `.dsSeparator` and their levels, and the families `.dsAccent` to `.dsInfo`).
- Every role of `DSColorTheme` is optional; a role the app leaves out keeps Apple's value.
- On watchOS, which is always dark, the default colors take their dark values; 2.2.0 drew the light ones.
- `designSystemTheme(_:)` is `dsTheme(_:)`.

**Other**

- Typography is removed: `JdsTypographyScale`, `jdsTypographyScale(_:)`, `font(size:weight:)` and `FontSize`.
- `JdsSystemSymbol` is `DSSystemSymbol`. It is not `ExpressibleByStringLiteral`, and its four symbols (`magnifyingglass`, `plus`, `xmark`, `xmarkCircleFill`) are removed: declare the ones the app uses.
- `jdsPadding` is `dsPadding`. `JdsListBackgroundColor(_:)` is `dsListBackgroundColor(_:)` and takes any shape style.
- `controlSizeS` to `controlSizeXL` start at each platform's default control size: 44 pt on iOS, iPadOS and watchOS, 28 pt on macOS, 66 pt on tvOS and 60 pt on visionOS (2.2.0 used 44 pt everywhere).
- `JdsGlassButtonGroup` is `DSGlassButtonGroup`, not available on visionOS, where the glass button styles use `.bordered` and `.borderedProminent`.

### Added

**Buttons**

- `.dsGlass` and `.dsGlassProminent`.
- `tint:` on every button style. The destructive role tints with the theme's error color, and a tint you pass wins over it. On visionOS, where Apple fills both `.bordered` and `.borderedProminent` with the tint, only the primary and prominent styles take the accent on their own.
- `dsMenu(_:tint:)`: a `Menu` with the look of a button hierarchy. Not on watchOS.
- `DSCopyButton(_:copiedTitle:action:)`: confirms a copy for a moment and announces it.
- `.buttonStyle(.dsCard(_:))`: a card that is a button. On tvOS it is Apple's `.card`.

**Forms and controls**

- `dsForm`, `dsField`, `dsValidated`, `dsFieldMessage`, `DSValidator`, `DSValidation`, `DSFormValidation`, and `DSFormStyle` (`.ds`), Apple's grouped form. When Return is blocked by an invalid value, VoiceOver reads the message; on the last field, Return moves the focus to the first invalid field instead of submitting.
- `DSFormValidation.allValid(in:)`: true only when every field in the list has a valid result, so a form nobody has touched is not valid.
- `dsSwitch`: Apple's `.switch`. It keeps the color Apple gives it on each platform until the theme sets an `accent` or you pass `tint:`.
- `dsCheckbox` (Apple's `.checkbox` on macOS; the other platforms have none, so the package makes it with SF Symbols). The checkbox shows the mixed state of a `Toggle(sources:isOn:)`.
- `dsCircular` and `dsLinear`.

**Content and layout**

- `dsCard` with the variants `filled`, `elevated` and `bordered`, `DSCardAppearance` (`default`, `grouped`, `tinted(_:)`) and a border; `dsCardVariant(_:)` and `dsCardAppearance(_:)` for a container.
- `.labelStyle(.ds)`, with icon edge, spacing, alignment, icon tint and `.ds(status:)`. The icon stays on the first line by default; pass `.center` when it stands for the whole text and `.top` when it is larger than the text.
- `.labeledContentStyle(.dsFigure)`, a large value with its caption, and `.dsCardHeader`.
- `DSWelcomeView` and `DSFeatureRow`.
- `DSQRCode(_:label:variant:cornerVariant:appearance:failureSymbol:icon:cornerIcon:)`, with square, rounded or circular modules, corners with their own frame and center, `DSQRCodeAppearance` for the colors of the modules, the corners and the background, and a symbol for a text too long for a code. Not on watchOS.
- `dsDropZone(for:isEnabled:action:)`. Not on tvOS or watchOS.
- `DSDivider`, `DSRemoteImage`, `DSLoadMoreRow(isLoading:hasFailed:loadMore:)`, `dsScreenScroll()`, `dsKeepsClearOfFold()`.
- `dsCornerStyle(_:)` with `capsule`, `fixed(_:)` and `concentric(minimum:)`.
- `dsAnimation(_:reduced:value:)`, which follows Reduce Motion.
- `Label`, `Button` and `Tab` initializers with a `DSSystemSymbol`.

**Feedback**

- `DSBanner`, which VoiceOver reads when it appears and when its message changes, and `dsBanner(_:)`, `dsLoading(_:message:)`, `dsSkeleton(_:appearance:)`, `DSAppUpdateView` and `dsAppUpdate(_:texts:systemSymbol:onUpdate:onDismiss:)`. The update button opens the URL of `DSAppUpdate` and then calls `onUpdate`.

**Theme and tokens**

- `dsTheme(_:)` also tints the system's controls with `accent` when the theme sets it, even if that accent is another role, and prominent buttons and menus draw the family's `prominentLabel` when the theme sets it.
- On a selected row the label roles take Apple's styles, so the text stays readable.
- Success, warning and info families; inverse, dimming and shadow roles; `Color` statics for the roles stored as colors.
- `iconSizeS`, the `raised` and `floating` shadows and the `opacityDisabledControl` and `opacityPressedContent` tokens.

**Documentation and demo**

- `Documentation/Theme.md`: how the theme works and which roles each component uses.
- A demo app for iOS, macOS, visionOS, tvOS and watchOS.
