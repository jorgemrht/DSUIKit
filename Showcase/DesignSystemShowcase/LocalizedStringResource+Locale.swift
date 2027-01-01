import Foundation

extension LocalizedStringResource {
  func resolved(in locale: Locale) -> String {
    var resource = self
    resource.locale = locale
    return String(localized: resource)
  }
}
