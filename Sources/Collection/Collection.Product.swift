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

extension Collection.Product: Swift::RandomAccessCollection
where First: Swift::RandomAccessCollection, Second: Swift::RandomAccessCollection {
    @inlinable
    public func index(_ i: Index, offsetBy distance: Int) -> Index {
        let target = offset(of: i) + distance
        precondition(target >= .zero && target <= count)
        guard target < count else { return endIndex }
        let split = target.quotientAndRemainder(dividingBy: second.count)
        return Index(
            first: first.index(first.startIndex, offsetBy: split.quotient),
            second: second.index(second.startIndex, offsetBy: split.remainder)
        )
    }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        offset(of: end) - offset(of: start)
    }

    @inlinable
    func offset(of i: Index) -> Int {
        guard i.first < first.endIndex else { return count }
        return first.distance(from: first.startIndex, to: i.first) * second.count
            + second.distance(from: second.startIndex, to: i.second)
    }
}

extension Collection.Product: Swift::Sendable
where First: Swift::Sendable, Second: Swift::Sendable {}
