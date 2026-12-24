extension Collection.Shares {
    public struct Index {
        @usableFromInline
        let position: Int

        @usableFromInline
        let range: Swift::Range<Base.Index>

        @inlinable
        init(position: Int, range: Swift::Range<Base.Index>) {
            self.position = position
            self.range = range
        }
    }
}

extension Collection.Shares.Index: Swift::Comparable {
    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.position == rhs.position
    }

    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.position < rhs.position
    }
}

extension Collection.Shares.Index: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(position)
    }
}

extension Collection.Shares.Index: Swift::Sendable where Base.Index: Swift::Sendable {}
