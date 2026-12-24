extension Collection {
    public struct Place<Bound: Swift::Comparable> {
        @usableFromInline
        let range: Swift::Range<Bound>?

        @inlinable
        init(_ range: Swift::Range<Bound>?) {
            self.range = range
        }
    }
}

extension Collection.Place {
    @inlinable
    static var end: Self { Self(nil) }
}

extension Collection.Place: Swift::Comparable {
    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.range == rhs.range
    }

    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        guard let left = lhs.range else { return false }
        guard let right = rhs.range else { return true }
        return left.lowerBound < right.lowerBound
    }
}

extension Collection.Place: Swift::Hashable where Bound: Swift::Hashable {
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(range)
    }
}

extension Collection.Place: Swift::Sendable where Bound: Swift::Sendable {}
