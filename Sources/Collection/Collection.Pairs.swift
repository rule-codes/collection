extension Collection {
    public struct Pairs<Base: Swift::Sequence> {
        @usableFromInline
        let base: Base

        @inlinable
        public init(base: Base) {
            self.base = base
        }
    }
}

extension Collection.Pairs: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(base.makeIterator())
    }
}

extension Collection.Pairs where Base: Swift::Collection {
    @inlinable
    func pair(_ first: Base.Index, _ second: Base.Index) -> Collection.Place<Base.Index> {
        Collection.Place(second == base.endIndex ? nil : first..<second)
    }

    @inlinable
    func pair(after index: Base.Index, by distance: Int, limitedBy limit: Base.Index) -> Collection.Place<Base.Index>? {
        guard let first = base.index(index, offsetBy: distance, limitedBy: limit), first != base.endIndex else {
            return nil
        }
        return pair(first, base.index(after: first))
    }
}

extension Collection.Pairs: Swift::Collection where Base: Swift::Collection {
    @inlinable
    public var startIndex: Collection.Place<Base.Index> {
        let first = base.startIndex
        guard first != base.endIndex else { return .end }
        return pair(first, base.index(after: first))
    }

    @inlinable
    public var endIndex: Collection.Place<Base.Index> { .end }

    @inlinable
    public subscript(position: Collection.Place<Base.Index>) -> (Base.Element, Base.Element) {
        guard let range = position.range else { preconditionFailure() }
        return (base[range.lowerBound], base[range.upperBound])
    }

    @inlinable
    public func index(after i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        guard let range = i.range else { preconditionFailure() }
        return pair(range.upperBound, base.index(after: range.upperBound))
    }

    @inlinable
    public func index(_ i: Collection.Place<Base.Index>, offsetBy distance: Int) -> Collection.Place<Base.Index> {
        guard distance > .zero, let range = i.range else { return moved(i, by: distance) }
        guard let moved = pair(after: range.upperBound, by: distance - 1, limitedBy: base.endIndex) else {
            preconditionFailure()
        }
        return moved
    }

    @inlinable
    public func index(
        _ i: Collection.Place<Base.Index>,
        offsetBy distance: Int,
        limitedBy limit: Collection.Place<Base.Index>
    ) -> Collection.Place<Base.Index>? {
        guard distance > .zero, let range = i.range else { return moved(i, by: distance, until: limit) }
        guard limit >= i else { return index(i, offsetBy: distance) }
        guard limit > i else { return nil }
        return pair(after: range.upperBound, by: distance - 1, limitedBy: limit.range?.lowerBound ?? base.endIndex)
    }

    @inlinable
    public func distance(from start: Collection.Place<Base.Index>, to end: Collection.Place<Base.Index>) -> Int {
        steps(from: start, to: end)
    }
}

extension Collection.Pairs: Collection.Positioned where Base: Swift::Collection {
    @inlinable
    func steps(from start: Collection.Place<Base.Index>, to end: Collection.Place<Base.Index>) -> Int {
        switch (start.range, end.range) {
        case (let first?, let last?): base.distance(from: first.lowerBound, to: last.lowerBound)
        case (let first?, nil): base.distance(from: first.upperBound, to: base.endIndex)
        case (nil, let last?): -base.distance(from: last.upperBound, to: base.endIndex)
        case (nil, nil): .zero
        }
    }

    @inlinable
    func position(of i: Collection.Place<Base.Index>) -> Int {
        i.range.map { base.distance(from: base.startIndex, to: $0.lowerBound) }
            ?? base.dropFirst().count
    }

    @inlinable
    func index(at position: Int) -> Collection.Place<Base.Index> {
        let first = base.index(base.startIndex, offsetBy: position)
        return pair(first, base.index(after: first))
    }
}

extension Collection.Pairs: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        precondition(i > startIndex)
        let second = i.range?.lowerBound ?? base.index(before: base.endIndex)
        return Collection.Place(base.index(before: second)..<second)
    }
}

extension Collection.Pairs: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension Collection.Pairs: Swift::Sendable where Base: Swift::Sendable {}

extension Collection.Pairs: Swift.Equatable where Base: Swift.Equatable {}
extension Collection.Pairs: Swift.Hashable where Base: Swift.Hashable {}
