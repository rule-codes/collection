extension Collection {
    public struct Runs<Base: Swift::Collection> {
        @usableFromInline
        let base: Base

        @usableFromInline
        let joins: (Base.Element, Base.Element) -> Bool

        public let startIndex: Collection.Place<Base.Index>

        @inlinable
        public init(base: Base, where joins: @escaping (Base.Element, Base.Element) -> Bool) {
            self.base = base
            self.joins = joins
            self.startIndex = Self.run(in: base, from: base.startIndex, where: joins)
        }
    }
}

extension Collection.Runs {
    @inlinable
    static func run(
        in base: Base,
        from lower: Base.Index,
        where joins: (Base.Element, Base.Element) -> Bool
    ) -> Collection.Place<Base.Index> {
        guard lower < base.endIndex else { return .end }
        var last = lower
        var upper = base.index(after: lower)
        while upper < base.endIndex, joins(base[last], base[upper]) {
            last = upper
            base.formIndex(after: &upper)
        }
        return Collection.Place(lower..<upper)
    }
}

extension Collection.Runs: Swift::Collection {
    @inlinable
    public var endIndex: Collection.Place<Base.Index> { .end }

    @inlinable
    public subscript(position: Collection.Place<Base.Index>) -> Base.SubSequence {
        guard let range = position.range else { preconditionFailure() }
        return base[range]
    }

    @inlinable
    public func index(after i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        guard let range = i.range else { preconditionFailure() }
        return Self.run(in: base, from: range.upperBound, where: joins)
    }
}

extension Collection.Runs: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        precondition(i > startIndex)
        let upper = i.range?.lowerBound ?? base.endIndex
        var lower = base.index(before: upper)
        while lower > base.startIndex {
            let previous = base.index(before: lower)
            guard joins(base[previous], base[lower]) else { break }
            lower = previous
        }
        return Collection.Place(lower..<upper)
    }
}
