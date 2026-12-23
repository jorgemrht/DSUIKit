import Foundation
import Observation

public struct DSFormValidation<Field: Hashable & CaseIterable>: Equatable {
  public private(set) var results: [Field: DSValidationResult] = [:]
  let requests = DSValidationRequests<Field>()

  public init() {}

  public static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.results == rhs.results
  }

  public subscript(field: Field) -> DSValidationResult? {
    results[field]
  }

  public var hasErrors: Bool {
    results.values.contains { !$0.isValid }
  }

  public var firstInvalid: Field? {
    firstInvalid(in: Array(Field.allCases))
  }

  public func firstInvalid(in order: [Field]) -> Field? {
    order.first { results[$0].isInvalid }
  }

  func firstBlocking(in order: [Field]) -> Field? {
    firstInvalid(in: order) ?? firstInvalid
  }

  public func allValid(in fields: [Field]) -> Bool {
    fields.allSatisfy { results[$0]?.isValid == true }
  }

  @MainActor
  @discardableResult
  public mutating func validate<Validator: DSValidator>(
    _ field: Field,
    value: Validator.Value,
    using validator: Validator
  ) -> DSValidationResult {
    requests.add(field)
    return update(field, value: value, using: validator)
  }

  @MainActor
  mutating func update<Validator: DSValidator>(
    _ field: Field,
    value: Validator.Value,
    using validator: Validator
  ) -> DSValidationResult {
    let result = validator.validate(value)
    if results[field] != result {
      results[field] = result
    }
    return result
  }

  public mutating func reset(_ field: Field) {
    results[field] = nil
  }

  public mutating func reset() {
    results.removeAll()
  }
}

@Observable
@MainActor
final class DSValidationRequests<Field: Hashable> {
  private(set) var identifiers: [Field: UUID] = [:]

  nonisolated init() {}

  func add(_ field: Field) {
    identifiers[field] = UUID()
  }
}

extension DSFormValidation {
  @MainActor
  func invalidField(requestedSince previous: [Field: UUID], in order: [Field]) -> Field? {
    firstBlocking(in: order).flatMap { requests.identifiers[$0] == previous[$0] ? nil : $0 }
  }
}
