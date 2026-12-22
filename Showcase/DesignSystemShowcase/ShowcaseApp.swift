import DSUIKit
import SwiftUI

@main
struct ShowcaseApp: App {
  @State private var appearance = ShowcaseAppearance.system
  @State private var theme = ShowcaseTheme.default
  @State private var language = ShowcaseLanguage.system
  @State private var selection: ShowcaseSection?

  var body: some Scene {
    WindowGroup {
      ShowcaseRootView(appearance: $appearance, theme: $theme, language: $language, selection: $selection)
        .preferredColorScheme(appearance.colorScheme)
        .tint(.dsAccent)
        .dsTheme(theme.theme)
        .environment(\.showcaseTheme, theme)
        .environment(\.locale, language.locale)
    }
  }
}

enum ShowcaseAppearance: CaseIterable, Identifiable {
  case system
  case light
  case dark

  var id: Self {
    self
  }

  var title: LocalizedStringResource {
    switch self {
    case .system: .rootAppearanceSystem
    case .light: .rootAppearanceLight
    case .dark: .rootAppearanceDark
    }
  }

  var colorScheme: ColorScheme? {
    switch self {
    case .system: nil
    case .light: .light
    case .dark: .dark
    }
  }
}

extension EnvironmentValues {
  @Entry var showcaseTheme = ShowcaseTheme.default
}

enum ShowcaseTheme: CaseIterable, Identifiable {
  case `default`
  case custom

  var id: Self {
    self
  }

  var title: LocalizedStringResource {
    switch self {
    case .default: .rootThemeDefault
    case .custom: .rootThemeCustom
    }
  }

  var theme: DSTheme {
    switch self {
    case .default: .default
    case .custom: .custom
    }
  }
}

enum ShowcaseLanguage: CaseIterable, Identifiable {
  case system
  case english
  case spanish

  var id: Self {
    self
  }

  var title: LocalizedStringResource {
    switch self {
    case .system: .rootLanguageSystem
    case .english: .rootLanguageEnglish
    case .spanish: .rootLanguageSpanish
    }
  }

  var locale: Locale {
    switch self {
    case .system: .autoupdatingCurrent
    case .english: Locale(identifier: "en")
    case .spanish: Locale(identifier: "es_ES")
    }
  }
}
