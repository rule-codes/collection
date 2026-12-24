extension Collection.Product {
    public struct Iterator {
        @usableFromInline
        var first: First.Iterator

        @usableFromInline
        let second: Second

        @usableFromInline
        var row: (element: First.Element, rest: Second.Iterator)?

        @inlinable
        init(first: First.Iterator, second: Second) {
            self.first = first
            self.second = second
            self.row = nil
        }
    }
}

extension Collection.Product.Iterator: Swift::IteratorProtocol {
    @inlinable
    public mutating func next() -> (First.Element, Second.Element)? {
        if let element = row?.rest.next(), let row { return (row.element, element) }
        guard !second.isEmpty, let element = first.next() else {
            row = nil
            return nil
        }
        var rest = second.makeIterator()
        let start = rest.next()
        row = (element, rest)
        return start.map { (element, $0) }
    }
}

extension Collection.Product.Iterator: Swift::Sendable
where
    First.Iterator: Swift::Sendable,
    First.Element: Swift::Sendable,
    Second: Swift::Sendable,
    Second.Iterator: Swift::Sendable
{}
