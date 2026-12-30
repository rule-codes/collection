public import Cardinal

extension Collection {
    public struct Shares<Base: Swift::Collection> {
        @usableFromInline
        let base: Base

        public let count: Int

        @usableFromInline
        let size: Int

        @usableFromInline
        let larger: Int

        @inlinable
        public init?(base: Base, count: Cardinal) {
            guard let shares = Int(exactly: count), shares > .zero || base.isEmpty else { return nil }
            let split = base.count.quotientAndRemainder(dividingBy: Swift::max(shares, 1))
            self.base = base
            self.count = shares
            self.size = split.quotient
            self.larger = split.remainder
        }
    }
}

extension Collection.Shares {
    @inlinable
    func size(at position: Int) -> Int {
        position < larger ? size + 1 : size
    }

    @inlinable
    func share(at position: Int, from lower: Base.Index) -> Index {
        Index(position: position, range: lower..<base.index(lower, offsetBy: size(at: position)))
    }
}

extension Collection.Shares: Swift::Sequence {
    public typealias Element = Base.SubSequence
}

extension Collection.Shares: Swift::Collection {
    @inlinable
    public var startIndex: Index { share(at: .zero, from: base.startIndex) }

    @inlinable
    public var endIndex: Index { Index(position: count, range: base.endIndex..<base.endIndex) }

    @inlinable
    public subscript(position: Index) -> Base.SubSequence {
        precondition(position < endIndex)
        return base[position.range]
    }

    @inlinable
    public func index(after i: Index) -> Index {
        precondition(i < endIndex)
        let next = i.position + 1
        return next < count ? share(at: next, from: i.range.upperBound) : endIndex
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

extension Collection.Shares: Collection.Positioned {
    @inlinable
    func position(of i: Index) -> Int { i.position }

    @inlinable
    func index(at position: Int) -> Index {
        let offset = position * size + Swift::min(position, larger)
        return share(at: position, from: base.index(base.startIndex, offsetBy: offset))
    }
}

extension Collection.Shares: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        precondition(i.position > .zero)
        let previous = i.position - 1
        let upper = i.range.lowerBound
        return Index(
            position: previous,
            range: base.index(upper, offsetBy: -size(at: previous))..<upper
        )
    }
}

extension Collection.Shares: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension Collection.Shares: Swift::Sendable where Base: Swift::Sendable {}

extension Collection.Shares: Swift.Equatable where Base: Swift.Equatable {}
extension Collection.Shares: Swift.Hashable where Base: Swift.Hashable {}
