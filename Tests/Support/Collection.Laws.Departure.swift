import Collection

extension Collection.Laws {
    package enum Departure: String, CaseIterable, Codable, Sendable {
        case element
        case after
        case before
        case forward
        case backward
    }
}

extension Collection.Laws.Departure {
    package func callAsFunction<View: Swift::BidirectionalCollection>(_ view: View) {
        switch self {
        case .element: _ = view[view.endIndex]
        case .after: _ = view.index(after: view.endIndex)
        case .before: _ = view.index(before: view.startIndex)
        case .forward: _ = view.index(view.startIndex, offsetBy: view.count + 1)
        case .backward: _ = view.index(view.endIndex, offsetBy: -view.count - 1)
        }
    }
}
