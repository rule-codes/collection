extension Collection.Pieces {
    public struct Index {
        @usableFromInline
        let range: Swift::Range<Base.Index>

        @inlinable
        init(range: Swift::Range<Base.Index>) {
            self.range = range
        }
    }
}

extension Collection.Pieces.Index: Swift::Comparable {
    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.range.lowerBound == rhs.range.lowerBound
    }

    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.range.lowerBound < rhs.range.lowerBound
    }
}

extension Collection.Pieces.Index: Swift::Hashable where Base.Index: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(range.lowerBound)
    }
}

extension Collection.Pieces.Index: Swift::Sendable where Base.Index: Swift::Sendable {}
