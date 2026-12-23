public import Cardinal

extension Collection {
    public struct Strided<Base: Swift::Collection> {
        @usableFromInline
        let base: Base

        @usableFromInline
        let step: Int

        @inlinable
        public init?(base: Base, step: Cardinal) {
            guard step > .zero else { return nil }
            self.base = base
            self.step = Int(clamping: step)
        }
    }
}

extension Collection.Strided: Swift::Collection {
    @inlinable
    public var startIndex: Base.Index { base.startIndex }

    @inlinable
    public var endIndex: Base.Index { base.endIndex }

    @inlinable
    public subscript(position: Base.Index) -> Base.Element { base[position] }

    @inlinable
    public func index(after i: Base.Index) -> Base.Index {
        precondition(i < endIndex)
        return base.index(i, offsetBy: step, limitedBy: endIndex) ?? endIndex
    }

    @inlinable
    public func index(_ i: Base.Index, offsetBy distance: Int) -> Base.Index {
        moved(i, by: distance)
    }

    @inlinable
    public func index(_ i: Base.Index, offsetBy distance: Int, limitedBy limit: Base.Index) -> Base.Index? {
        moved(i, by: distance, until: limit)
    }

    @inlinable
    public func distance(from start: Base.Index, to end: Base.Index) -> Int {
        steps(from: start, to: end)
    }
}

extension Collection.Strided: Collection.Positioned {
    @inlinable
    func position(of i: Base.Index) -> Int {
        let split = base.distance(from: startIndex, to: i).quotientAndRemainder(dividingBy: step)
        return split.remainder == .zero ? split.quotient : split.quotient + 1
    }

    @inlinable
    func index(at position: Int) -> Base.Index {
        base.index(startIndex, offsetBy: position * step)
    }
}

extension Collection.Strided: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Base.Index) -> Base.Index {
        precondition(i > startIndex)
        return i < endIndex ? base.index(i, offsetBy: -step) : moved(i, by: -1)
    }
}

extension Collection.Strided: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension Collection.Strided: Swift::Sendable where Base: Swift::Sendable {}
