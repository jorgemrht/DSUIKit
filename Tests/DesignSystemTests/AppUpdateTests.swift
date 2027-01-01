@testable import DSUIKit
import Foundation
import Testing

struct AppUpdateTests {
  @Test func `app update keeps its values`() throws {
    let url = try #require(URL(string: "https://apps.apple.com"))
    let forced = DSAppUpdate(isRequired: true, url: url)
    #expect(forced.isRequired)
    #expect(forced.url == url)
    #expect(!DSAppUpdate(isRequired: false, url: url).isRequired)
  }

  @Test func `update texts keep every resource`() {
    let texts = DSAppUpdateTexts(
      title: "title",
      message: "message",
      updateButtonTitle: "update",
      dismissButtonTitle: "dismiss"
    )
    #expect(String(localized: texts.title) == "title")
    #expect(String(localized: texts.message) == "message")
    #expect(String(localized: texts.updateButtonTitle) == "update")
    #expect(String(localized: texts.dismissButtonTitle) == "dismiss")
  }
}
