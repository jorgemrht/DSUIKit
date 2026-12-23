public enum DSTextFieldState: Sendable, CaseIterable {
  case normal
  case error
}

extension DSTextFieldState {
  init(_ result: DSValidationResult?) {
    self = result.isInvalid ? .error : .normal
  }

  func resolved(in context: DSFieldContext?) -> DSTextFieldState {
    self == .normal ? DSTextFieldState(context?.result) : self
  }
}
