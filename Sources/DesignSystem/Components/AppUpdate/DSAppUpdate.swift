import Foundation

public struct DSAppUpdate: Sendable {
  public let isRequired: Bool
  public let url: URL

  public init(isRequired: Bool, url: URL) {
    self.isRequired = isRequired
    self.url = url
  }
}

public struct DSAppUpdateTexts: Sendable {
  public let title: LocalizedStringResource
  public let message: LocalizedStringResource
  public let updateButtonTitle: LocalizedStringResource
  public let dismissButtonTitle: LocalizedStringResource

  public init(
    title: LocalizedStringResource,
    message: LocalizedStringResource,
    updateButtonTitle: LocalizedStringResource,
    dismissButtonTitle: LocalizedStringResource
  ) {
    self.title = title
    self.message = message
    self.updateButtonTitle = updateButtonTitle
    self.dismissButtonTitle = dismissButtonTitle
  }
}
