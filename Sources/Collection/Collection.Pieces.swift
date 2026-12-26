public import Cardinal

extension Collection {
    public struct Pieces<Base: Swift::Collection> {
        @usableFromInline
        let starts: Collection.Strided<Base>

        public let startIndex: Collection.Place<Base.Index>

        @inlinable
        public init?(base: Base, size: Cardinal) {
            guard let starts = Collection.Strided(base: base, step: size) else { return nil }
            self.starts = starts
            self.startIndex = Collection.Place(
                base.isEmpty ? nil : base.startIndex..<starts.index(after: base.startIndex)
            )
        }
    }
}

extension Collection.Pieces {
    @inlinable
    func lower(of i: Collection.Place<Base.Index>) -> Base.Index {
        i.range?.lowerBound ?? starts.endIndex
    }

    @inlinable
    func piece(from lower: Base.Index) -> Collection.Place<Base.Index> {
        Collection.Place(lower == starts.endIndex ? nil : lower..<starts.index(after: lower))
    }
}

extension Collection.Pieces: Swift::Collection {
    @inlinable
    public var endIndex: Collection.Place<Base.Index> { .end }

    @inlinable
    public subscript(position: Collection.Place<Base.Index>) -> Base.SubSequence {
        guard let range = position.range else { preconditionFailure() }
        return starts.base[range]
    }

    @inlinable
    public func index(after i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        guard let range = i.range else { preconditionFailure() }
        return piece(from: range.upperBound)
    }

    @inlinable
    public func index(_ i: Collection.Place<Base.Index>, offsetBy distance: Int) -> Collection.Place<Base.Index> {
        piece(from: starts.index(lower(of: i), offsetBy: distance))
    }

    @inlinable
    public func index(
        _ i: Collection.Place<Base.Index>,
        offsetBy distance: Int,
        limitedBy limit: Collection.Place<Base.Index>
    ) -> Collection.Place<Base.Index>? {
        starts.index(lower(of: i), offsetBy: distance, limitedBy: lower(of: limit)).map { piece(from: $0) }
    }

    @inlinable
    public func distance(from start: Collection.Place<Base.Index>, to end: Collection.Place<Base.Index>) -> Int {
        starts.distance(from: lower(of: start), to: lower(of: end))
    }
}

extension Collection.Pieces: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        let upper = lower(of: i)
        return Collection.Place(starts.index(before: upper)..<upper)
    }
}

extension Collection.Pieces: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension Collection.Pieces: Swift::Sendable where Base: Swift::Sendable, Base.Index: Swift::Sendable {}
