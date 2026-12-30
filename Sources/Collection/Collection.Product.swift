extension Collection {
    public struct Product<First: Swift::Sequence, Second: Swift::Collection> {
        @usableFromInline
        let first: First

        @usableFromInline
        let second: Second

        @inlinable
        public init(_ first: First, _ second: Second) {
            self.first = first
            self.second = second
        }
    }
}

extension Collection.Product: Swift::Sequence {
    public typealias Element = (First.Element, Second.Element)

    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(first: first.makeIterator(), second: second)
    }
}

extension Collection.Product: Swift::Collection where First: Swift::Collection {
    @inlinable
    public var count: Int { first.count * second.count }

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
        guard let target = target(of: i, by: distance) else { preconditionFailure() }
        return target
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int, limitedBy limit: Index) -> Index? {
        guard distance < .zero ? limit <= i : limit >= i else {
            return index(i, offsetBy: distance)
        }
        return target(of: i, by: distance).flatMap { target in
            (distance < .zero ? target >= limit : target <= limit) ? target : nil
        }
    }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        let width = second.count
        let rows = first.distance(from: start.first, to: end.first)
        let columns = column(of: end) - column(of: start)
        if rows > .zero, columns < .zero { return (rows - 1) * width + (width + columns) }
        if rows < .zero, columns > .zero { return (rows + 1) * width + (columns - width) }
        return rows * width + columns
    }
}

extension Collection.Product where First: Swift::Collection {
    @inlinable
    func column(of i: Index) -> Int {
        second.distance(from: second.startIndex, to: i.second)
    }

    @inlinable
    func target(of i: Index, by distance: Int) -> Index? {
        guard distance != .zero else { return i }
        let width = second.count
        guard width > .zero else { return nil }
        let split = distance.quotientAndRemainder(dividingBy: width)
        var rows = split.quotient
        var column = column(of: i)
        if split.remainder >= width - column {
            rows += 1
            column -= width
        }
        column += split.remainder
        if column < .zero {
            rows -= 1
            column += width
        }
        let bound = rows < .zero ? first.startIndex : first.endIndex
        guard let row = first.index(i.first, offsetBy: rows, limitedBy: bound),
            row < first.endIndex || column == .zero
        else { return nil }
        return Index(first: row, second: second.index(second.startIndex, offsetBy: column))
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
where First: Swift::RandomAccessCollection, Second: Swift::RandomAccessCollection {}

extension Collection.Product: Swift::Sendable
where First: Swift::Sendable, Second: Swift::Sendable {}

extension Collection.Product: Swift.Equatable where First: Swift.Equatable, Second: Swift.Equatable {}
extension Collection.Product: Swift.Hashable where First: Swift.Hashable, Second: Swift.Hashable {}
