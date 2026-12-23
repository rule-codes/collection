extension Collection.Product {
    public struct Index {
        @usableFromInline
        let first: First.Index

        @usableFromInline
        let second: Second.Index

        @inlinable
        init(first: First.Index, second: Second.Index) {
            self.first = first
            self.second = second
        }
    }
}

extension Collection.Product.Index: Swift::Comparable {
    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.first == rhs.first && lhs.second == rhs.second
    }

    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.first == rhs.first ? lhs.second < rhs.second : lhs.first < rhs.first
    }
}

extension Collection.Product.Index: Swift::Sendable
where First.Index: Swift::Sendable, Second.Index: Swift::Sendable {}
