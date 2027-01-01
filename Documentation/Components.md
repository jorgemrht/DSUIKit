# Components

Every name uses the `DS` or `ds` prefix. Styles apply with the matching SwiftUI modifier, so they also reach every control below the view that sets them.

- [Which one to use](#which-one-to-use)
- [What they share](#what-they-share)
- [Buttons](#buttons)
- [Inputs](#inputs)
- [Forms](#forms)
- [Loading and feedback](#loading-and-feedback)
- [Cards, labels and figures](#cards-labels-and-figures)
- [Welcome, prompts and messages](#welcome-prompts-and-messages)
- [Images and codes](#images-and-codes)
- [Lists, sheets and layout](#lists-sheets-and-layout)

The colors and the tokens are in [Theme and tokens](Theme.md).

## Which one to use

Start with Apple's component and add a style of the package where there is one. Navigation, lists, sheets, toolbars, menus, pickers, search and progress are Apple's.

| For | Use |
| --- | --- |
| The main action of a screen, only one per screen | `.buttonStyle(.dsPrimary)` |
| Another action, a quiet one | `.dsSecondary`, `.dsTertiary` |
| A destructive action | `role: .destructive` on `.dsSecondary` or `.dsTertiary`. Keep the primary look for an action that loses nothing |
| A button while its action runs | `.dsBusy(_:title:)` |
| A symbol alone | `DSIconButton`, or `.dsIcon` on a `Button` |
| Actions that float above content | `.dsGlass`, `.dsGlassProminent`, `.dsGlassIcon` |
| Text input | `TextField` or `SecureField` with `.dsTextField(…)`; several lines, `DSTextArea` |
| On and off | `Toggle` with `.toggleStyle(.dsSwitch)` or `.dsCheckbox` |
| A form, with or without validation | `Form` with `.formStyle(.ds)`, and `dsForm` with `dsField` |
| First load, when you know the shape of the content | `.dsSkeleton(…)` |
| First load, when you do not | Apple's `ProgressView` |
| An action that blocks the screen, such as a payment | `.dsLoading(…)` |
| Nothing to show, or a load that failed with nothing on screen | Apple's `ContentUnavailableView` |
| A load that failed while the content is still there | `DSBanner`, or Apple's `alert` when it needs an answer |
| The next page of a list | `DSLoadMoreRow` |
| A bar whose color has a meaning | `ProgressView` with `.progressViewStyle(.dsLinear(tint:))` |
| A group of related content, with a title | `GroupBox` with `.groupBoxStyle(.ds)`; on tvOS and watchOS, `.dsCard()` |
| A card behind one view, a card that is a button | `.dsCard()`, `.buttonStyle(.dsCard)` |
| A figure with its caption, the header of a card | `LabeledContent` with `.dsFigure` or `.dsCardHeader` |
| A symbol beside text, a warning or an OK inside a text | `Label` with `.labelStyle(.ds(…))` or `.ds(status: .warning)` |
| The welcome of an app | `DSWelcomeView`; with a first step, on macOS, tvOS and visionOS, `DSWelcomeSplitView` |
| A question or a reason, with one or two buttons | `DSPromptView` |
| What's New, or a message the others do not fit | `DSMessageView` |

## What they share

| Convention | How it works |
| --- | --- |
| Appearance | Buttons and toggles are Apple's controls and take a `tint`; progress is Apple's, with `tint(_:)`, and `dsLinear` takes a `tint` too. Cards, text fields and skeletons have `.default` and `.tinted(_:)`; `.tinted(_:)` takes a role such as `.dsSuccess` or any color, and the skeleton a `Color`. The QR code has only `.default`. Every color of an appearance is a shape style, so it can be a role, and `color` reads it back as a `Color` when it is one; `nil` leaves an optional part out. Pass them with a leading dot, never by naming the type. |
| Corner style | `dsCornerStyle(_:)` on a container changes the border shape of text buttons and cards below it and, on macOS but not on Mac Catalyst, of fields and text areas. A value passed to a component always wins. |
| Card variant | `dsCardVariant(_:)` on a container sets the variant of every `dsCard()` and `.ds` group box below it, and `dsCardAppearance(_:)` its appearance, such as `.grouped` on a grouped background. A value passed to the card or the style always wins. |
| Text field variant | `dsTextFieldVariant(_:)` on a container sets the variant of every `dsTextField()` below it. A variant passed to `dsTextField` always wins. |
| Texts | The package defines no text. Every text it takes is a `LocalizedStringResource`, never a `String` or a `LocalizedStringKey`, including the `Label`, `Button` and `Tab` initializers with a `DSSystemSymbol`. Only the `highlights` of `DSWelcomeSplitView` are Apple's `Label`, which also takes a `LocalizedStringResource`. |
| Symbols | The app passes every symbol as a `DSSystemSymbol`. The only ones the package brings are those of the checkbox, of an error in a field and of `dsBusy`, and the defaults of `DSCopyButton` and `DSBanner`, which the app can replace. |
| Accessibility | Controls Apple has are Apple's, with their accessibility. The few the package makes, such as the checkbox outside macOS or the bar of `dsLinear` on the Mac, keep the behavior of the control they stand for. The skeleton shimmer and `dsAnimation` follow Reduce Motion. |

A literal works as a text (`"Save"`), and so does a String Catalog symbol (`.save`). A text that comes from data needs an interpolation: `"\(title)"`. Inside a Swift package a literal looks for its translation in the app: use the symbol, or `LocalizedStringResource("Save", bundle: #bundle)`.

Declare each symbol once for the whole app:

```swift
extension DSSystemSymbol {
  static let delete = Self("trash")
}

Button("Delete", systemSymbol: .delete, role: .destructive, action: delete)
Image(systemSymbol: .delete)
```

The package already tells VoiceOver about banners, copies, the title of a busy button, the message of `dsLoading`, the loading title of a retried page, the count of a full `DSTextArea` and the first invalid field. Do not announce them again, or they are read twice.

## Buttons

| Component | What it is | Options |
| --- | --- | --- |
| `dsPrimary`, `dsSecondary`, `dsTertiary` | Apple's `.borderedProminent`, `.bordered` and `.borderless` | tint, corner style (not on `dsTertiary`) |
| `dsGlass`, `dsGlassProminent` | Apple's `.glass`, with its monochrome label, and `.glassProminent` with the theme's tint | tint, corner style |
| `dsIcon`, `DSIconButton`, `dsGlassIcon` | Icon-only circular button on the same native styles | hierarchy (primary, secondary, tertiary); tint on `dsIcon` and `dsGlassIcon` |
| `dsBusy` | Shows that a button is working | busy or not, a title for the meantime |
| `ds` (`menuStyle`) | Apple's `.button` menu style with the look of a button hierarchy; not on watchOS, which has no `Menu` | hierarchy, tint |
| `DSCopyButton` | Button that confirms a copy for a moment | titles, symbols, action |
| `dsCard` (`buttonStyle`) | A card that is a button; Apple's `.card` on tvOS | variant, corner style, padding, appearance, border |

Every button is a SwiftUI `Button` with Apple's own style, so sizes, states, focus and hover are the system's on each platform. Set the size with `controlSize` and `buttonSizing`, not with a frame around the label.

### Color

- The primary and the tertiary take the theme's tint, and the secondary Apple's gray background.
- A `dsSecondary` with no tint of its own keeps the background Apple gives `.bordered`, and its label the color Apple gives it: the accent on iOS and iPadOS, the normal text color on macOS, tvOS and watchOS.
- The `.destructive` role takes the error color unless you pass a tint. The exceptions keep Apple's look: `dsSecondary` on macOS, and the primary and the secondary on tvOS.
- On tvOS the primary also keeps Apple's gray plate until the theme sets an accent or you pass a tint.
- In an inactive window of the Mac, a label gives up the color of the theme wherever Apple takes the color of the button away.

### Buttons on visionOS

- Apple's buttons keep the width of their label even with `.buttonSizing(.flexible)`, so these do too.
- Buttons are already glass there, so the glass styles use `.bordered` and `.borderedProminent`.
- Apple draws those two the same and fills both with the tint, so only the primary and prominent styles take the accent on their own. The others keep the system's material, or the soft error background when they are destructive, unless you pass a tint.
- The label on a tint is black or white, unless the theme sets the `prominentLabel` of that tint.
- A destructive `dsTertiary` keeps its text in the normal color and draws only its symbol in the error color. With only a text it has no red, so its words have to say what it does.
- A destructive `dsIcon` or `DSIconButton` without a border takes the soft error background. For a symbol alone use one of those two, not `dsTertiary` with `.labelStyle(.iconOnly)`.
- The role stays in every case.

### Icon and glass buttons

- For a button that floats above content, use `.dsGlassIcon(hierarchy: .primary)`.
- On the Mac a round button is as tall as Apple's other buttons of its size, whatever its symbol. Apple's own circle follows the symbol, so one with `ellipsis` is half as tall.
- `DSIconButton` takes no tint. For one, use `.buttonStyle(.dsIcon(tint:))` on a `Button`.
- To make glass buttons that sit close together merge and morph, put them in Apple's `GlassEffectContainer(spacing:)`, with a spacing token such as `.spacingS`. visionOS does not have it.
- A button in a toolbar takes no `ds` style and is not a `DSIconButton`, because the bar already draws the glass around it. Write `Button("Add", systemSymbol: .add, action: add)`, and give the main one `role: .confirm`.

### Show Borders

With Show Borders on, a `dsIcon` or `DSIconButton` without a border, and the button of a field, draw a circle around their symbol, because the system draws none for a symbol alone. A card that is a button draws its outline.

### dsBusy

An indicator in the color of the label, and no answer to another press or to its keyboard shortcut until the work ends. Put it on the button, not on a container, because it reaches every button below it:

```swift
Button(.signIn, action: signIn)
  .buttonStyle(.dsPrimary)
  .buttonSizing(.flexible)
  .dsBusy(isSigningIn, title: .signingIn)
```

- It works on the button styles of this section that take a label or a symbol, not on `dsCard` or a menu. On a button with one of Apple's own styles it only disables it.
- It takes the place of `.disabled(isSaving)`: the button keeps its look and its focus while it works, although VoiceOver says that it is dimmed, because it does not answer.
- The indicator appears when the work lasts more than an instant, so a quick action does not make the button flicker.
- Without a `title` the indicator takes the place of the label and the button keeps its size. With one, the button shows it next to the indicator, so a button that is not flexible can get wider.
- VoiceOver keeps the name of the button and reads the title as its value, and also says it when the work starts on a button that is already on screen. Pass one unless the screen already says what is happening.

## Inputs

| Component | What it is | Options |
| --- | --- | --- |
| `dsTextField`, `dsTextFieldVariant` | Apple's `.automatic`, `.plain` or `.bordered` text field style on a `TextField` or `SecureField`, with a title, a message and accessories around it | variant (automatic, plain, bordered), title, message, system symbol, accessory, state, error announcement, corner style (shows on macOS only), appearance |
| `DSTextFieldAccessory` | Trailing element of a field | clear button (while editing, or always; always on tvOS and watchOS), system symbol, button, text |
| `DSTextArea` | Multi-line input: a vertical `TextField` in Apple's `.bordered` style; not on tvOS or watchOS | title, prompt, minimum lines, maximum length, character count, state, corner style (shows on macOS only), appearance |
| `dsSwitch`, `dsCheckbox` | Apple's `.switch`, and `.checkbox` on macOS | tint |

### Text fields

- The state is `normal` or `error`; the system draws the focus.
- An error is drawn in the error color with a symbol next to the message, or next to the title when there is no message, so it does not depend on color alone. On visionOS only the symbol takes the error color.
- A hint goes in the `message`, such as "At least 8 characters". The error takes its place while there is one.
- On tvOS and watchOS, where Apple's `.bordered` draws nothing, the `bordered` variant uses `.automatic`. Apple gives every field a background there, so the three variants look the same.
- On the watch, a field with a button does not draw its leading symbol, because they leave no room for the text.
- The corner style is Apple's `textInputBorderShape(_:)`, which only macOS draws: a capsule or the system's rounded rectangle, which takes no radius, so `fixed` and `concentric` look the same. On the other platforms the system chooses the shape.

### DSTextArea

- It needs a title or a prompt, which is its name for VoiceOver.
- On macOS, Return submits it and Option-Return adds a line, as in any native text field.
- On iOS, iPadOS and visionOS Return adds a line, so its `onSubmit` in `dsField` does not run there: people move on with the keyboard toolbar of `dsForm` or by tapping another field.
- With a maximum length, what does not fit is not typed, wherever the cursor is: the iPhone vibrates and VoiceOver says the count.

### Switch and checkbox

- The switch keeps Apple's color on each platform, green on iOS, until the theme sets an `accent` or you pass a tint. The checkbox takes the theme's accent.
- Only macOS has a checkbox, so on the other platforms the package makes one with SF Symbols. It shows the on, off and mixed states.

## Forms

| Component | What it is | Options |
| --- | --- | --- |
| `DSFormStyle` (`.ds`) | Apple's grouped form, with the system background and rows unless the theme sets a grouped background and its secondary level; macOS always keeps Apple's rows, and tvOS its rows and its background | none |
| `dsForm` | Gives the fields below it the validation and, when it receives a focus binding, the focus and an optional keyboard toolbar (iOS only) | validation, focus, focus order, keyboard toolbar texts |
| `dsField` | Moves the focus to the next field on Return, or keeps it in the field when its value is invalid, and validates when the field changes or loses focus; needs a `dsForm` with a focus binding | field, value, validator, submit action |
| `dsValidated`, `dsFieldMessage` | Validation and message for controls without focus, such as a picker; a form made only of these uses `dsForm(validation:)` | field, value, validator, result |
| `DSValidator`, `DSValidation`, `DSValidationResult` | The rule the app supplies and its result | message as a localized resource |
| `DSFormValidation` | Results of every field, held by the app | first invalid field, has errors, all valid |

Validation is optional. The app writes the rules, `dsForm` shares the results and the focus, and `dsField` connects each control:

```swift
enum AccountField: Hashable, CaseIterable {
  case name
  case country
}

struct AccountForm: View {
  @State private var name = ""
  @State private var country: String?
  @State private var validation = DSFormValidation<AccountField>()
  @FocusState private var focus: AccountField?

  private let nameRule = DSValidation<String> { $0.isEmpty ? .invalid("Enter your name") : .valid }
  private let countryRule = DSValidation<String?> { $0 == nil ? .invalid("Choose a country") : .valid }

  var body: some View {
    Form {
      TextField("Name", text: $name)
        .accessibilityLabel("Name", isEnabled: !name.isEmpty)
        .dsTextField(.plain)
        .dsField(AccountField.name, value: name, validator: nameRule, onSubmit: submit)

      Picker("Country", selection: $country) {
        Text("Not chosen").tag(String?.none)
        Text("Spain").tag(String?.some("ES"))
      }
      .dsFieldMessage(validation[.country])
      .dsValidated(AccountField.country, value: country, validator: countryRule)

      Button("Create account", action: submit)
    }
    .formStyle(.ds)
    .dsForm(validation: $validation, focus: $focus, order: [.name])
  }

  private func submit() {
    validation.validate(.name, value: name, using: nameRule)
    validation.validate(.country, value: country, using: countryRule)
    guard validation.allValid(in: [.name, .country]) else {
      focus = validation.firstInvalid(in: [.name])
      return
    }
  }
}
```

### Where each modifier goes

- `dsForm` goes on the `Form` itself.
- `dsField`, `dsValidated` and `dsFieldMessage` go on the control, not on a container, because the field context is inherited by everything below the view that sets it.
- A field whose enum type differs from the one given to `dsForm` does nothing: it stops in debug builds and logs a fault in release builds.
- A `Picker` takes its message from `dsFieldMessage`, because SwiftUI does not allow a custom picker style. Text fields and text areas show theirs on their own.
- Inside a form use the `.plain` variant, because the row is already the background of the field. Outside, `.bordered` with a `title`.
- On tvOS a button in a row of the form shows its focus with Apple's own row, so give it no style there: `.dsTertiary`, like Apple's `.borderless`, shows none.

### Validating before sending

- A field that has not been validated yet has no result, so it is neither valid nor invalid. `hasErrors` is `false` in an untouched form, and Return on the last field does call `onSubmit`.
- So validate every field before sending, from the submit button and from `onSubmit` alike, and check them with `allValid(in:)`, which is true only when every field in the list has a valid result.
- Pass only the fields that have a validator, because the others never have a result. An empty list is valid.

### Order and focus

- `dsForm` follows the declaration order of the field enum for Return and for the keyboard toolbar.
- When the enum also has cases for controls that do not take focus, such as pickers, pass `order` with only the cases that do. Otherwise Return on the last text field moves the focus to a control that has none.
- `DSFormValidation.firstInvalid` also follows declaration order, and `firstInvalid(in:)` takes the same `order`.
- On the last field, Return does not call `onSubmit` while a field is invalid: it moves the focus to the first invalid field and VoiceOver reads its message. An invalid control that takes no focus, such as a picker, only has its message read.
- To show a picker that is out of sight, scroll to it with Apple's `ScrollViewReader`. Put the `.id(…)` of each control right before its `dsField` or `dsValidated`: in another place the scroll does nothing on some platforms.
- A text field of the watch does not take the focus from code, so there the form scrolls to the first invalid field each time you validate that field, as from its submit button, with or without a focus binding.

### VoiceOver in a form

- When the app validates the form, as from its submit button, VoiceOver reads the message of the first invalid field too. `dsForm` does it for you: do not announce it again.
- A field with no `title` has only its placeholder, so once it has text VoiceOver reads the text and not the name of the field, as with Apple's own. Give it the name with Apple's `accessibilityLabel(_:isEnabled:)` while it is not empty. The fields of `DSFeedbackView` already do.

### Rules

Validation rules come from the app. The library runs them and shows the result under the field. `DSValidation.all` joins several rules in one.

An email address inside a message becomes a link, as in any `Text`, so write "Write a complete email address" and not an example of one.

The rule of an amount checks its text. Apple's `TextField(_:value:format:)` reads the number at the start and ignores the rest: with "25zx" on screen, a `DSValidation<Decimal>` receives 25. Reading the text with a format style does the same. Bind the field to a `String`, and accept only a text that is a number from start to end:

```swift
let amountRule = DSValidation<String> { text in
  let text = text.trimmingCharacters(in: .whitespaces)
  guard let amount = text.wholeMatch(of: .localizedDecimal(locale: .current))?.output, amount > 0 else {
    return .invalid(.invalidAmount)
  }
  return .valid
}
```

## Loading and feedback

| Component | What it is | Options |
| --- | --- | --- |
| `DSBanner` | Message anchored to an edge, with a symbol for each status so that it is not only a color | status (success, warning, error, info), name of the status for VoiceOver, a system symbol of your own, optional action, optional dismiss |
| `dsBanner` | The banner look for any view | status |
| `dsLoading` | Blocks a view or a whole screen with a progress card | optional message, shape of the veil |
| `dsLinear` (`progressViewStyle`) | Apple's `.linear` progress bar, which on the Mac keeps its color in an inactive window | tint |
| `dsSkeleton` | Turns the view into its own loading placeholder | message for VoiceOver, appearance |
| `DSLoadMoreRow` | Last row of a paginated list | loading state, failure state, loading title, retry button title, load action |
| `dsAppUpdate`, `DSAppUpdateView` | Optional or forced app update prompt; a forced one stays until the app takes it away | texts, system symbol, actions |
| `DSFeedbackView` | Form to send feedback: a topic, a message, an optional email and a switch to include the device information; not on tvOS or watchOS | topics, texts, system symbols, device information on or off at first, send action |

### DSBanner

```swift
DSBanner(.noConnection, status: .error, statusLabel: .error, buttonTitle: .tryAgain) {
  reload()
} onDismiss: {
  isBannerShown = false
}
```

- It can offer one action, which goes under the message. The action does not close the banner: clear its state there.
- Without `onDismiss` it has no close button.
- VoiceOver reads it when it appears and when its message changes. With a `statusLabel`, it says the status before the message, as in "Error, No connection".
- On visionOS the color of `dsBanner` goes over Apple's `.bar` material until the theme sets a `background`, so it hides what scrolls below it.

### dsLoading

- The veil is a rectangle that reaches the edges of the screen, under the bars. It does not cover the bar with the buttons of a sheet on the Mac.
- On a view with rounded corners pass its shape, as in Apple's `background(_:in:)`: `dsLoading(isLoading, in: .rect(cornerRadius: .cornerRadiusL))`.
- The indicator is Apple's gray one, or in the accent when the theme sets it (not on macOS).
- VoiceOver says the message when the loading starts, also on a screen that appears already loading, and nothing without one.

### dsSkeleton

Use it on the real view with sample data. VoiceOver finds only the message you pass, so pass one unless the screen already says that it is loading.

### DSLoadMoreRow

- It asks for the next page on its own when it is on screen, and again each time its parent updates. So set the loading state, and clear the failure, before the load action returns. With an `async` model that does both before its first `await`, that is `Task.immediate { await model.loadNextPage() }`.
- Leave the row out when there are no more pages, or it keeps asking.
- After a failure it stops asking, and shows a button that calls the load action again. The row has no other text, so the title of that button also says what failed.
- The loading title is the name of the indicator for VoiceOver, which also says it after a press of the retry button.

### dsLinear

Apple's linear progress bar turns gray in an inactive window of the Mac, such as a panel that stays on screen while another app is active. When its color has a meaning, use `dsLinear`, which keeps it:

```swift
ProgressView(value: 0.9) { Text(.storage) }
  .progressViewStyle(.dsLinear(tint: .dsWarning))
```

- With no tint of its own it takes the `tint(_:)` around it, which is the theme's `accent` when the theme sets one, and Apple's color when not.
- On macOS, and on Mac Catalyst with the Mac idiom, the package draws the bar, in `.dsFill.secondary` with an edge in `.dsFill.tertiary`, with the size, the labels and the accessibility of Apple's. Everywhere else it is Apple's own.
- A progress with no known amount, or one that follows a range of dates, is always Apple's, so it does turn gray.
- The bar has no animation of its own.

For any other progress use Apple's styles, tinted with a role, such as `ProgressView(value: 0.6).progressViewStyle(.circular).tint(.dsAccent)`.

### DSFeedbackView

Present it in Apple's `sheet`; it brings its own navigation bar. The app sends the `DSFeedback` it receives in `onSend`: the form closes when that returns, and when it throws it shows an alert and keeps what the person wrote.

```swift
.sheet(isPresented: $isPresented) {
  DSFeedbackView(topics: topics, texts: texts, symbols: DSFeedbackSymbols(close: .close, send: .send)) { feedback in
    try await api.send(feedback)
  }
}
```

The package does not read any device information. It only tells the app, in `includesDeviceInformation`, whether the person agrees to send it.

## Cards, labels and figures

| Component | What it is | Options |
| --- | --- | --- |
| `dsCard`, `dsCardVariant`, `dsCardAppearance` | Background that clips its content, for any view and platform | variant (background, shadow, bordered), corner style, padding (24 pt, or 12 pt on the watch), appearance, 1 pt border |
| `ds` (`groupBoxStyle`) | Apple's `GroupBox` with the look of `dsCard`; not on tvOS or watchOS | the options of `dsCard` |
| `ds` (`labelStyle`) | Label style for Apple's `Label` | icon edge (leading or trailing), spacing, vertical alignment (first line by default), icon tint or status |
| `dsFigure`, `dsCardHeader` (`labeledContentStyle`) | A large value with its caption; the header line of a card | system symbol on `dsFigure` |
| `DSFeatureRow` | A symbol with a title and a subtitle, for a `DSWelcomeView`, a `DSPromptView`, a `DSMessageView` or anywhere else | title, subtitle, system symbol |
| `DSDivider` | Apple's `Divider`, in the theme's separator color when the theme sets it | color (any shape style) |

### Cards

- Use a `GroupBox` with `.groupBoxStyle(.ds)` for a group of related content, above all when it has a title.
- Use `dsCard` on tvOS and watchOS, which have no `GroupBox`, and to put a card behind a single view.
- Use `.buttonStyle(.dsCard)` when the whole card is a button.

A group box takes the same variants, and `dsCardVariant(_:)` and `dsCardAppearance(_:)` reach it too. SwiftUI does not pass the style on to a group box inside another: set it on the inner one as well.

```swift
GroupBox {
  Text(.agreement)
} label: {
  Text(.agreementTitle)
}
.groupBoxStyle(.ds(.bordered))
```

- In a `DSCardAppearance`, `background` paints the `background` variant and `secondaryBackground` the `shadow` and `bordered` ones.
- A card tells its content which corners it has: a card with the `concentric` corner style inside it, or Apple's `ConcentricRectangle`, follows them.
- A card with the `capsule` corner style is Apple's `Capsule` while it is low. As it grows, with several lines or with larger text, its corners stop growing at the radius its padding allows, so they do not cut the content. With a padding of zero it is always a `Capsule`, which clips what reaches its ends.
- The title of a `dsCardHeader` is a heading for VoiceOver. With an accessibility text size, and always on the watch, its value goes under a title that does not fit beside it.

### Labels

A status line, such as a warning or an OK inside a text, is a `Label` with `.labelStyle(.ds(status: .warning))`.

The icon stays on the first line by default, on either edge, as in the system's `Label`. When the text takes several lines, `alignment` moves it:

| Alignment | Use it for |
| --- | --- |
| `.firstTextBaseline` (default) | an icon the size of the text, which reads as part of the first line |
| `.center` | an icon that stands for the whole text, such as an avatar or a trailing checkmark or chevron |
| `.top` | an icon larger than the text, such as the symbol of a feature row |

- The icon takes the width that Apple's `labelReservedIconWidth(_:)` reserves, so the titles of several rows line up. Keep that width in a `@ScaledMetric`, so it grows with the text and the icon does not cover the title.
- Set the font on the `Label`, not only on its title: `Label { … } icon: { … }.labelStyle(.ds(iconEdge: .trailing)).font(.caption)`. The first line aligns the baselines, so an icon that keeps a larger font than the title sits higher than the text; with the same font it is centered on the capital letters. When the two fonts must differ, pass `.center`.

### Rows with a symbol or an avatar

`DSFeatureRow` is a native `Label` whose title holds both texts. Its symbol goes above the texts with an accessibility text size and on the watch. A symbol wider than its column, such as `person.3.fill`, extends past it on both sides without reaching the text, so leave the row a margin. A row with other content is built the same way:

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

An avatar row, a person's initials or a symbol in a filled circle beside a name and a detail, is the same `Label`, as in Apple's `Label` page: the circle is part of the icon, drawn with `background(_:in:)`, and the label style only lays it out. There is no avatar type and no circle option on the style. Keep the size of the circle in a `@ScaledMetric`, so it grows with the text and the initials still fit:

```swift
struct PersonRow: View {
  @ScaledMetric private var avatarSize = CGFloat.iconSizeL

  let name: String
  let detail: String
  let initials: String

  var body: some View {
    Label {
      VStack(alignment: .leading) {
        Text(name).font(.headline)
        Text(detail).foregroundStyle(.dsLabel.secondary)
      }
    } icon: {
      Text(initials)
        .font(.subheadline.weight(.bold))
        .frame(width: avatarSize, height: avatarSize)
        .background(.dsFill, in: .circle)
        .accessibilityHidden(true)
    }
    .labelStyle(.ds(spacing: .spacingS))
  }
}
```

For a symbol, put `Image(systemSymbol:)` in the same frame and circle. On tvOS, where the text is larger, `controlSizeXL` leaves room for it.

## Welcome, prompts and messages

| Component | What it is | Options |
| --- | --- | --- |
| `DSWelcomeView` | The welcome of an app, the same on every platform: its icon, the title, a row for each thing it does and one button | icon (any image, such as the one of the app), title, `DSFeatureRow` rows, button title, action |
| `DSWelcomeSplitView` | A welcome in two columns: the app on one side and, on the other, a card with the first step and the button. Only on macOS, tvOS and visionOS | icon (any image), title, subtitle, short features (Apple's `Label`), card title, card subtitle, any view inside the card, button title, action |
| `DSPromptView` | A message with one or two buttons, such as the reason for a permission or a question before starting | system symbol, title, a subtitle or any view of your own, button title and action, second button title and action |
| `DSMessageView` | A full screen with one message and the content you want, such as What's New, when the ones above do not fit: the title at the top, any view you pass in the middle and the buttons at the bottom, the main one first | header, subtitle, content, footnote, actions, or `onClose` for a close button on the trailing side instead of actions (not on watchOS, where a sheet has its own), maximum width, for example for content in columns |

- **Welcome in two columns**: in a narrow window the card goes under the text. In a sheet of the Mac it takes 1120 × 640 pt.
- **Before a permission**: Apple allows one button alone before the system's alert, titled "Continue", with no "Not now" and no close button.
- **Content of a prompt**: the symbol, the title and the subtitle go at the top and the buttons at the bottom. A view of your own has all the space between them, in the middle of it by default: to put it right under the title, give it `.frame(maxHeight: .infinity, alignment: .top)`.
- **Buttons**: in all of them but the card of a welcome in two columns, the buttons are as wide as the column and, on the Mac, take Apple's extra large size. In the `actions` of a `DSMessageView` use `.dsPrimary` and `.dsSecondary`, not the glass ones: Apple keeps [Liquid Glass](https://developer.apple.com/design/human-interface-guidelines/materials#Liquid-Glass) for what floats above the content.
- **Keyboard**: Return presses the main button of a prompt or a welcome, and Escape the second one of a prompt, so make it the one that declines.
- **Scrolling**: the content of a `DSMessageView` scrolls only when it does not fit.
- **In a sheet of the Mac**: these views keep their own size. Add no frame and no `.presentationSizing(.fitted)`, which makes the sheet taller than most screens.

## Images and codes

| Component | What it is | Options |
| --- | --- | --- |
| `DSRemoteImage` | Apple's `AsyncImage` with a failure state, which it also reaches with no connection | content mode, failure symbol, accessibility label, URL session |
| `DSQRCode` | QR code, black on white by default; not on watchOS | square, rounded or circular modules, corner variant, appearance (modules, corners, background), failure symbol, centre icon, corner icon |
| `DSSystemSymbol` | Typed SF Symbol name | none |

### DSRemoteImage

- An image that fills takes the space it is given and clips the photo to it, so give it a height or an aspect ratio.
- VoiceOver reads its label on the photo, on the indicator while it loads and, when the photo fails, on the symbol in its place, which it does not call an image. Without a label all three are hidden from it.
- It loads with `URLSession.shared`. Pass a session of your own, or `nil` to use the one the app sets with `asyncImageURLSession(_:)`. With the session Apple uses by default, an image with no connection may stay loading instead of showing its failure.
- Like Apple's `AsyncImage`, it keeps the photo in memory at its full size, however small it looks: one of 24 megapixels takes about 95 MB. Ask the server for the photo at the size you show.

### DSQRCode

- The default is black on white, whatever the theme and in Dark Mode too.
- `appearance` sets its colors. `.init(corners: Color(.brand))` colors only the three corners, and without `corners` they follow `modules`.
- Keep dark modules and corners on a light background: some readers do not read a light code on a dark background.
- Use colors with one value for light and dark: a role or a system color such as `.indigo` gets lighter in Dark Mode. To use roles, keep the code in light: `.environment(\.colorScheme, .light)`. Smart Invert leaves the code as it is.
- A code holds up to 2,331 bytes of text, or 1,273 with an icon, which needs a higher error correction. A longer text shows `failureSymbol`, or an empty space without one, and VoiceOver skips it.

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

## Lists, sheets and layout

| Component | What it is | Options |
| --- | --- | --- |
| `dsFittedSheet` | Makes a sheet as tall as its content, and follows it when it changes. Content that does not fit scrolls | none |
| `dsScreenScroll` | Makes a screen scroll only when its content is taller than the screen | none |
| `dsDropZone` | Dashed area that accepts a drop, with a solid, thicker border while a drop is over it; not on tvOS or watchOS | type, enabled, corner style, padding |
| `dsListBackgroundColor` | Background of a list | shape style |
| `dsPadding` | Padding by edge or by axis; for the same value on every edge, use Apple's `padding(_:)` with a token | tokens |
| `dsKeepsClearOfFold` | Fold avoidance: the content goes after the fold or, when the space before it is more than twice as large, before it | none |
| `dsAnimation` | `animation(_:value:)` that does not animate, or animates gently, while Reduce Motion is on | an Apple animation, such as `.snappy` or `.smooth`; an optional `reduced` animation; the value to watch |

### dsFittedSheet

```swift
.sheet(isPresented: $isPresented) {
  VStack(spacing: .spacingS) {
    Text(.sortTitle).font(.title2.bold())
    SortOptions(selection: $order)
  }
  .padding(.spacingM)
  .dsFittedSheet()
}
```

- Put it on the content of Apple's `sheet` and, with a `NavigationStack`, on the view inside it, so the height of the bar counts.
- Keep the buttons in the content: a bar added at the bottom, outside `dsFittedSheet`, covers its end.
- It brings its own `ScrollView`, so it is not for a `List`, a `Form`, a `DSMessageView`, a welcome or a `DSPromptView`.
- On watchOS and on an iPhone in landscape, where the system gives a sheet the whole screen, it only makes the content scroll.

### dsDropZone

Not everyone can drag, so offer another way next to it, such as Apple's `PasteButton` or a button that opens a file.

### dsAnimation

`dsAnimation(_:reduced:value:)` reads `accessibilityReduceMotion`. While it is on, it passes `reduced` to `animation(_:value:)`: `nil` by default, so the view changes without moving, or a gentle Apple animation such as `.easeInOut` for a change that should still be seen, such as an opacity fade.

- The Accessibility guidelines ask to reduce motion, not every change: tighter springs and fades instead of movement. A movement stays a movement with any animation, so use `reduced` for changes that do not move, and change the transition itself to turn movement into a fade.
- The package adds no durations or curves of its own.
- It covers only that modifier: `withAnimation { }` is a function, not a view, and cannot read the environment, so code that animates with it reads `accessibilityReduceMotion` itself.
