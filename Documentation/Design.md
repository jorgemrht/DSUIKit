# Color palette

The palette of DSUIKit for version 27 of Apple's platforms: 42 roles, each named by what it is for. A role an app does not set keeps the value listed here.

Values are written as light, dark, and the same two with Increase Contrast. Unless a table says otherwise they are the ones of iOS and iPadOS.

## Labels

Text and symbols.

| Role | For | Light | Dark | Increase Contrast, light | Increase Contrast, dark |
| --- | --- | --- | --- | --- | --- |
| `.dsLabel` | Primary text | #000000 | #FFFFFF | #000000 | #FFFFFF |
| `.dsLabel.secondary` | Secondary text | #3C3C43 at 60 % | #EBEBF5 at 60 % | #3C3C43 at 80 % | #EBEBF5 at 70 % |
| `.dsLabel.tertiary` | Unavailable text | #3C3C43 at 30 % | #EBEBF5 at 30 % | #3C3C43 at 70 % | #EBEBF5 at 55 % |
| `.dsLabel.quaternary` | Watermarks | #3C3C43 at 18 % | #EBEBF5 at 16 % | #3C3C43 at 55 % | #EBEBF5 at 40 % |
| `.dsLabel.quinary` | The faintest marks | #3C3C43 at 9 % | #EBEBF5 at 8 % | #3C3C43 at 40 % | #EBEBF5 at 20 % |
| `.dsPlaceholder` | The text of an empty field | #3C3C43 at 60 % | #EBEBF5 at 60 % | #3C3C43 at 80 % | #EBEBF5 at 70 % |
| `.dsLink` | Text that works as a link | #007AFF | #0984FF | #007AFF | #0984FF |

## Backgrounds

A plain screen: its background, content grouped on it, and content grouped inside that.

| Role | Light | Dark | Increase Contrast, light | Increase Contrast, dark |
| --- | --- | --- | --- | --- |
| `.dsBackground` | #FFFFFF | #000000 | #FFFFFF | #000000 |
| `.dsBackground.secondary` | #F2F2F7 | #1C1C1E | #F2F2F7 | #1C1C1E |
| `.dsBackground.tertiary` | #FFFFFF | #2C2C2E | #FFFFFF | #2C2C2E |

## Grouped backgrounds

A grouped screen, like Settings: its background, the blocks of rows on it, and content grouped inside a block.

| Role | Light | Dark | Increase Contrast, light | Increase Contrast, dark |
| --- | --- | --- | --- | --- |
| `.dsGroupedBackground` | #F2F2F7 | #000000 | #EBEBF0 | #000000 |
| `.dsGroupedBackground.secondary` | #FFFFFF | #1C1C1E | #FFFFFF | #242426 |
| `.dsGroupedBackground.tertiary` | #F2F2F7 | #2C2C2E | #EBEBF0 | #363638 |

They are lighter in Dark Mode inside a sheet on iOS and iPadOS, and on macOS:

| Role | Sheet, dark | Sheet, Increase Contrast, dark | macOS, dark | macOS, Increase Contrast, dark |
| --- | --- | --- | --- | --- |
| `.dsGroupedBackground` | #1C1C1E | #242426 | #1E1E1E | #1E1E1E |
| `.dsGroupedBackground.secondary` | #2C2C2E | #363638 | #2C2C2E | #363638 |
| `.dsGroupedBackground.tertiary` | #3A3A3C | #444446 | #3A3A3C | #444446 |

Mac Catalyst uses #ECECEC, #FFFFFF and #D5D5D5 in light, and #1E1E1E, #323232 and #464646 in dark.

## Fills

The backgrounds of controls, from the strongest to the faintest.

| Role | Light | Dark | Increase Contrast, light | Increase Contrast, dark |
| --- | --- | --- | --- | --- |
| `.dsFill` | #787880 at 20 % | #787880 at 36 % | #787880 at 28 % | #787880 at 44 % |
| `.dsFill.secondary` | #787880 at 16 % | #787880 at 32 % | #787880 at 24 % | #787880 at 40 % |
| `.dsFill.tertiary` | #767680 at 12 % | #767680 at 24 % | #767680 at 20 % | #767680 at 32 % |
| `.dsFill.quaternary` | #747480 at 8 % | #767680 at 18 % | #747480 at 16 % | #767680 at 26 % |
| `.dsFill.quinary` | #747480 at 8 % | #767680 at 18 % | #747480 at 16 % | #767680 at 26 % |

On visionOS the first two levels take the value of the third, so white text on them can be read.

## Separators

| Role | For | Light | Dark | Increase Contrast, light | Increase Contrast, dark |
| --- | --- | --- | --- | --- | --- |
| `.dsSeparator` | Dividers and light outlines | #3C3C43 at 29 % | #545458 at 60 % | #3C3C43 at 37 % | #545458 at 68 % |
| `.dsSeparator.opaque` | Borders that hide what is behind | #C6C6C8 | #38383A | #8E8E93 | #7C7C80 |

## Accent and status

Five families, one for each meaning.

| Role | For | Light | Dark | Increase Contrast, light | Increase Contrast, dark |
| --- | --- | --- | --- | --- | --- |
| `.dsAccent` | The brand: primary actions, selection and focus | #0088FF | #0091FF | #1E6EF4 | #5CB8FF |
| `.dsError` | Errors and destructive actions | #FF383C | #FF4245 | #E9152D | #FF6165 |
| `.dsSuccess` | Something completed | #34C759 | #30D158 | #008932 | #4AD968 |
| `.dsWarning` | Warnings | #FF8D28 | #FF9230 | #C55300 | #FFA056 |
| `.dsInfo` | Information | #0088FF | #0091FF | #1E6EF4 | #5CB8FF |

`.dsAccent` starts as the AccentColor of the app; the table shows the system's, for an app that has none.

Each family has three more roles:

| Role | For | Value |
| --- | --- | --- |
| `.background` | A soft background of the color | The color at 12 % in light and 24 % in dark |
| `.label` | Text on the soft background | The color of primary text |
| `.prominentLabel` | Text and symbols on a solid fill of the color | #FFFFFF, and #000000 in Dark Mode with Increase Contrast |

## Overlays

| Role | For | Light | Dark |
| --- | --- | --- | --- |
| `.dsDimming` | The layer behind an overlay or a loading state | #000000 at 20 % | #000000 at 48 % |
| `.dsShadow` | Shadows | SwiftUI's default shadow | SwiftUI's default shadow |

## macOS

The accent and the status colors are the same. Labels, fills and separators are the Mac's own:

| Role | Light | Dark | Increase Contrast, light | Increase Contrast, dark |
| --- | --- | --- | --- | --- |
| `.dsLabel` | #000000 at 85 % | #FFFFFF at 85 % | #000000 | #FFFFFF |
| `.dsLabel.secondary` | #000000 at 50 % | #FFFFFF at 55 % | #000000 at 76 % | #FFFFFF at 70 % |
| `.dsLabel.tertiary` | #000000 at 26 % | #FFFFFF at 25 % | #000000 at 56 % | #FFFFFF at 50 % |
| `.dsLabel.quaternary` | #000000 at 10 % | #FFFFFF at 10 % | #000000 at 35 % | #FFFFFF at 30 % |
| `.dsLabel.quinary` | #000000 at 5 % | #FFFFFF at 5 % | #000000 at 15 % | #FFFFFF at 15 % |
| `.dsPlaceholder` | #000000 at 50 % | #FFFFFF at 55 % | #000000 at 76 % | #FFFFFF at 70 % |
| `.dsLink` | #0068DA | #419CFF | #0068DA | #419CFF |
| `.dsFill` | #000000 at 10 % | #FFFFFF at 10 % | #000000 at 50 % | #FFFFFF at 50 % |
| `.dsFill.secondary` | #000000 at 8 % | #FFFFFF at 8 % | #000000 at 15 % | #FFFFFF at 15 % |
| `.dsFill.tertiary` | #000000 at 5 % | #FFFFFF at 5 % | #000000 at 10 % | #FFFFFF at 10 % |
| `.dsFill.quaternary` | #000000 at 3 % | #FFFFFF at 3 % | #000000 at 5 % | #FFFFFF at 5 % |
| `.dsFill.quinary` | #000000 at 1 % | #FFFFFF at 1 % | #000000 at 3 % | #FFFFFF at 3 % |
| `.dsSeparator` | #000000 at 10 % | #FFFFFF at 10 % | #000000 at 35 % | #FFFFFF at 30 % |

## tvOS, watchOS and visionOS

Labels, the placeholder, links, plain backgrounds, fills and `.dsSeparator` are the ones each system draws. watchOS is always dark, so every other role takes its dark value there. On visionOS labels and fills adapt to the glass behind them.
