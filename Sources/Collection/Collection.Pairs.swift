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
    var windows: Collection.Windows<Base> {
        guard let windows = Collection.Windows(base: base, size: 2) else { preconditionFailure() }
        return windows
    }
}

extension Collection.Pairs: Swift::Collection where Base: Swift::Collection {
    @inlinable
    public var startIndex: Collection.Place<Base.Index> { windows.startIndex }

    @inlinable
    public var endIndex: Collection.Place<Base.Index> { .end }

    @inlinable
    public subscript(position: Collection.Place<Base.Index>) -> (Base.Element, Base.Element) {
        guard let range = position.range else { preconditionFailure() }
        return (base[range.lowerBound], base[base.index(after: range.lowerBound)])
    }

    @inlinable
    public func index(after i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        windows.index(after: i)
    }

    @inlinable
    public func index(_ i: Collection.Place<Base.Index>, offsetBy distance: Int) -> Collection.Place<Base.Index> {
        windows.index(i, offsetBy: distance)
    }

    @inlinable
    public func index(
        _ i: Collection.Place<Base.Index>,
        offsetBy distance: Int,
        limitedBy limit: Collection.Place<Base.Index>
    ) -> Collection.Place<Base.Index>? {
        windows.index(i, offsetBy: distance, limitedBy: limit)
    }

    @inlinable
    public func distance(from start: Collection.Place<Base.Index>, to end: Collection.Place<Base.Index>) -> Int {
        windows.distance(from: start, to: end)
    }
}

extension Collection.Pairs: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        windows.index(before: i)
    }
}

extension Collection.Pairs: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension Collection.Pairs: Swift::Sendable where Base: Swift::Sendable {}
