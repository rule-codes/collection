extension Collection.Pairs {
    public struct Iterator {
        @usableFromInline
        var base: Base.Iterator

        @usableFromInline
        var previous: Base.Element?

        @inlinable
        init(_ base: Base.Iterator) {
            self.base = base
            self.previous = nil
        }
    }
}

extension Collection.Pairs.Iterator: Swift::IteratorProtocol {
    @inlinable
    public mutating func next() -> (Base.Element, Base.Element)? {
        guard let first = previous ?? base.next(), let second = base.next() else { return nil }
        previous = second
        return (first, second)
    }
}

extension Collection.Pairs.Iterator: Swift::Sendable
where Base.Iterator: Swift::Sendable, Base.Element: Swift::Sendable {}
