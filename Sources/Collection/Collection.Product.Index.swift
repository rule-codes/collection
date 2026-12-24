extension Collection.Product where First: Swift::Collection {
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

extension Collection.Product.Index: Swift::Comparable where First: Swift::Collection {
    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.first == rhs.first && lhs.second == rhs.second
    }

    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.first == rhs.first ? lhs.second < rhs.second : lhs.first < rhs.first
    }
}

extension Collection.Product.Index: Swift::Hashable
where First: Swift::Collection, First.Index: Swift::Hashable, Second.Index: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(first)
        hasher.combine(second)
    }
}

extension Collection.Product.Index: Swift::Sendable
where First: Swift::Collection, First.Index: Swift::Sendable, Second.Index: Swift::Sendable {}
