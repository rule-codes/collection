extension Collection.Split {
    public struct Index {
        @usableFromInline
        let place: Collection.Place<Base.Index>

        @usableFromInline
        let splits: Int

        @inlinable
        init(place: Collection.Place<Base.Index>, splits: Int) {
            self.place = place
            self.splits = splits
        }
    }
}

extension Collection.Split.Index {
    @inlinable
    static var end: Self { Self(place: .end, splits: .zero) }
}

extension Collection.Split.Index: Swift::Comparable {
    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.place == rhs.place
    }

    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.place < rhs.place
    }
}

extension Collection.Split.Index: Swift::Hashable where Base.Index: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(place)
    }
}

extension Collection.Split.Index: Swift::Sendable where Base.Index: Swift::Sendable {}
