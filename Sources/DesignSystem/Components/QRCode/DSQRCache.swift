#if !os(watchOS)
struct DSQRCache {
  private struct Entry {
    let text: String
    let correction: DSQRCorrection
    let matrix: DSQRMatrix?
  }

  @MainActor static var shared = Self(capacity: 8)

  let capacity: Int
  private var entries: [Entry] = []

  init(capacity: Int) {
    self.capacity = capacity
  }

  mutating func matrix(
    for text: String,
    correction: DSQRCorrection,
    make: (String, DSQRCorrection) -> DSQRMatrix? = { DSQRMatrix.make($0, correction: $1) }
  ) -> DSQRMatrix? {
    let entry = if let index = entries.firstIndex(where: { $0.text == text && $0.correction == correction }) {
      entries.remove(at: index)
    } else {
      Entry(text: text, correction: correction, matrix: make(text, correction))
    }
    entries.append(entry)
    if entries.count > capacity {
      entries.removeFirst()
    }
    return entry.matrix
  }
}
#endif
