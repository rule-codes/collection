extension Collection {
    public struct Product<First: Swift::Collection, Second: Swift::Collection> {
        @usableFromInline
        let first: First

        @usableFromInline
        let second: Second

        public let count: Int

        @inlinable
        public init?(_ first: First, _ second: Second) {
            let product = first.count.multipliedReportingOverflow(by: second.count)
            guard !product.overflow else { return nil }
            self.first = first
            self.second = second
            self.count = product.partialValue
        }
    }
}

extension Collection.Product: Swift::Sequence {
    public typealias Element = (First.Element, Second.Element)
}

extension Collection.Product: Swift::Collection {
    @inlinable
    public var startIndex: Index {
        first.isEmpty || second.isEmpty
            ? endIndex
            : Index(first: first.startIndex, second: second.startIndex)
    }

    @inlinable
    public var endIndex: Index {
        Index(first: first.endIndex, second: second.startIndex)
    }

    @inlinable
    public subscript(position: Index) -> Element {
        precondition(position.first < first.endIndex)
        return (first[position.first], second[position.second])
    }

    @inlinable
    public func index(after i: Index) -> Index {
        precondition(i.first < first.endIndex)
        let next = second.index(after: i.second)
        return next < second.endIndex
            ? Index(first: i.first, second: next)
            : Index(first: first.index(after: i.first), second: second.startIndex)
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int) -> Index {
        moved(i, by: distance)
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int, limitedBy limit: Index) -> Index? {
        moved(i, by: distance, until: limit)
    }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        steps(from: start, to: end)
    }
}

extension Collection.Product: Swift::BidirectionalCollection
where First: Swift::BidirectionalCollection, Second: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        precondition(i > startIndex)
        return i.second > second.startIndex
            ? Index(first: i.first, second: second.index(before: i.second))
            : Index(first: first.index(before: i.first), second: second.index(before: second.endIndex))
    }
}

extension Collection.Product: Collection.Positioned {
    @inlinable
    func position(of i: Index) -> Int {
        guard i.first < first.endIndex else { return count }
        return first.distance(from: first.startIndex, to: i.first) * second.count
            + second.distance(from: second.startIndex, to: i.second)
    }

    @inlinable
    func index(at position: Int) -> Index {
        let split = position.quotientAndRemainder(dividingBy: second.count)
        return Index(
            first: first.index(first.startIndex, offsetBy: split.quotient),
            second: second.index(second.startIndex, offsetBy: split.remainder)
        )
    }
}

extension Collection.Product: Swift::RandomAccessCollection
where First: Swift::RandomAccessCollection, Second: Swift::RandomAccessCollection {}

extension Collection.Product: Swift::Sendable
where First: Swift::Sendable, Second: Swift::Sendable {}
