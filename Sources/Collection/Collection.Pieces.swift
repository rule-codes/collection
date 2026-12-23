public import Cardinal

extension Collection {
    public struct Pieces<Base: Swift::Collection> {
        @usableFromInline
        let starts: Collection.Strided<Base>

        @inlinable
        public init?(base: Base, size: Cardinal) {
            guard let starts = Collection.Strided(base: base, step: size) else { return nil }
            self.starts = starts
        }
    }
}

extension Collection.Pieces: Swift::Collection {
    @inlinable
    public var startIndex: Base.Index { starts.startIndex }

    @inlinable
    public var endIndex: Base.Index { starts.endIndex }

    @inlinable
    public subscript(position: Base.Index) -> Base.SubSequence {
        starts.base[position..<starts.index(after: position)]
    }

    @inlinable
    public func index(after i: Base.Index) -> Base.Index {
        starts.index(after: i)
    }

    @inlinable
    public func index(_ i: Base.Index, offsetBy distance: Int) -> Base.Index {
        starts.index(i, offsetBy: distance)
    }

    @inlinable
    public func index(_ i: Base.Index, offsetBy distance: Int, limitedBy limit: Base.Index) -> Base.Index? {
        starts.index(i, offsetBy: distance, limitedBy: limit)
    }

    @inlinable
    public func distance(from start: Base.Index, to end: Base.Index) -> Int {
        starts.distance(from: start, to: end)
    }
}

extension Collection.Pieces: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Base.Index) -> Base.Index {
        starts.index(before: i)
    }
}

extension Collection.Pieces: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension Collection.Pieces: Swift::Sendable where Base: Swift::Sendable {}
