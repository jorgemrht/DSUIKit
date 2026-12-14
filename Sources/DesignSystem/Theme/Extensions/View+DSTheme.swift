import SwiftUI

public extension View {
  func dsTheme(_ theme: DSTheme) -> some View {
    environment(\.dsTheme, theme)
  }
}
