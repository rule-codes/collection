extension Collection {
    public struct Split<Base: Swift::Collection> {
        @usableFromInline
        let base: Base

        @usableFromInline
        let separates: (Base.Element) -> Bool

        public let startIndex: Collection.Place<Base.Index>

        @inlinable
        public init(base: Base, where separates: @escaping (Base.Element) -> Bool) {
            self.base = base
            self.separates = separates
            self.startIndex = Collection.Place(
                base.startIndex..<(base.firstIndex(where: separates) ?? base.endIndex)
            )
        }
    }
}

extension Collection.Split where Base.Element: Swift::Equatable {
    @inlinable
    public init(base: Base, separator: Base.Element) {
        self.init(base: base, where: { $0 == separator })
    }
}

extension Collection.Split: Swift::Collection {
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
        guard range.upperBound < base.endIndex else { return .end }
        let lower = base.index(after: range.upperBound)
        return Collection.Place(lower..<(base[lower...].firstIndex(where: separates) ?? base.endIndex))
    }
}

extension Collection.Split: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        precondition(i > startIndex)
        let upper = i.range.map { base.index(before: $0.lowerBound) } ?? base.endIndex
        let separator = base[..<upper].lastIndex(where: separates)
        return Collection.Place((separator.map { base.index(after: $0) } ?? base.startIndex)..<upper)
    }
}
