# Contributing to DSUIKit

Contributions are welcome: bug reports, fixes, accessibility improvements and new components. Please follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Reporting a bug

Fill in the [bug report](https://github.com/jorgemrht/DSUIKit/issues/new?template=bug.yml). The smallest code that shows the problem is what helps most. For a security problem, follow [SECURITY.md](SECURITY.md) instead.

## Proposing a change

Open an issue before writing a new component or changing the public API, so the idea can be agreed before the work is done. Small fixes can go straight to a pull request.

1. Fork the repository and create a branch from `main`.
2. Make the change and add or update the tests.
3. Follow the style of the code around your change: 2 spaces and 120 columns. The SwiftFormat and SwiftLint configurations are kept outside the repository, and the maintainer formats and lints every change before merging.
4. Run the [tests](#tests).
5. If the public API or the use of a component changes, update its page in `Documentation/` in the same pull request.
6. Open a pull request that says what changed and why.

## Tests

```sh
xcodebuild test -scheme DSUIKit -destination 'platform=macOS'
xcodebuild test -scheme DSUIKit -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

For each pull request, GitHub runs them on every platform but Mac Catalyst, where it only builds the package, and also builds the example app.

They use Swift Testing and cover tokens, theme resolution and component models. Most check which role paints each part of a component; others draw a view and compare it with Apple's, or measure its layout. What a platform draws its own way, such as the content of a card on iOS and tvOS, the fields of tvOS and watchOS or the buttons of visionOS, is only covered on its simulator, not on macOS.

To see a component, open `Showcase/DesignSystemShowcase.xcodeproj`. Opening the package folder only shows the library scheme, which cannot be run.

## What a change has to respect

- Swift 6.4 and iOS 27 or later, on every platform the package supports. An API newer than 27 needs an `#available` guard.
- No third-party dependencies.
- Reuse before creating: a new look is a variant of an existing base (an enum case or a parameter), not a new type with copied code.
- Keep the public API small. Names follow Apple's terms, with one term per concept across the whole API.
- Everything the code shows is in English, and the source has no comments.
- Tests use Swift Testing, are parameterized with explicit input and expected pairs, and cover logic (models, tokens, theme resolution). A test renders a view only to check what logic cannot show, such as an overlap or a color.

## License

By contributing, you agree that your contribution is licensed under the [Apache License 2.0](LICENSE), as the rest of the project.
