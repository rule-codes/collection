public import Cardinal

extension Collection {
    public struct Pieces<Base: Swift::Collection> {
        @usableFromInline
        let starts: Collection.Strided<Base>

        public let startIndex: Index

        @inlinable
        public init?(base: Base, size: Cardinal) {
            guard let starts = Collection.Strided(base: base, step: size) else { return nil }
            self.starts = starts
            let first = base.startIndex
            self.startIndex = Index(range: first..<(base.isEmpty ? first : starts.index(after: first)))
        }
    }
}

extension Collection.Pieces {
    @inlinable
    func piece(from lower: Base.Index) -> Index {
        Index(range: lower..<(lower == starts.endIndex ? lower : starts.index(after: lower)))
    }
}

extension Collection.Pieces: Swift::Collection {
    @inlinable
    public var endIndex: Index { Index(range: starts.endIndex..<starts.endIndex) }

    @inlinable
    public subscript(position: Index) -> Base.SubSequence {
        precondition(position.range.lowerBound < starts.endIndex)
        return starts.base[position.range]
    }

    @inlinable
    public func index(after i: Index) -> Index {
        precondition(i.range.lowerBound < starts.endIndex)
        return piece(from: i.range.upperBound)
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int) -> Index {
        piece(from: starts.index(i.range.lowerBound, offsetBy: distance))
    }

    @inlinable
    public func index(_ i: Index, offsetBy distance: Int, limitedBy limit: Index) -> Index? {
        starts.index(i.range.lowerBound, offsetBy: distance, limitedBy: limit.range.lowerBound)
            .map { piece(from: $0) }
    }

    @inlinable
    public func distance(from start: Index, to end: Index) -> Int {
        starts.distance(from: start.range.lowerBound, to: end.range.lowerBound)
    }
}

extension Collection.Pieces: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        let upper = i.range.lowerBound
        return Index(range: starts.index(before: upper)..<upper)
    }
}

extension Collection.Pieces: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension Collection.Pieces: Swift::Sendable where Base: Swift::Sendable, Base.Index: Swift::Sendable {}

extension Collection.Pieces: Swift.Equatable where Base: Swift.Equatable {}
