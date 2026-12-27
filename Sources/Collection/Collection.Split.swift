public import Cardinal
public import Sequence

extension Collection {
    public struct Split<Base: Swift::Collection> {
        @usableFromInline
        let base: Base

        @usableFromInline
        let limit: Int?

        @usableFromInline
        let omission: Sequence.Omission

        @usableFromInline
        let separates: (Base.Element) -> Bool

        @usableFromInline
        var start: Index

        @inlinable
        public init(
            base: Base,
            limit: Cardinal? = nil,
            omitting omission: Sequence.Omission = .nothing,
            where separates: @escaping (Base.Element) -> Bool
        ) {
            self.base = base
            self.limit = limit.map { Int(clamping: $0) }
            self.omission = omission
            self.separates = separates
            self.start = .end
            self.start = piece(from: base.startIndex, after: .zero)
        }
    }
}

extension Collection.Split where Base.Element: Swift::Equatable {
    @inlinable
    public init(
        base: Base,
        separator: Base.Element,
        limit: Cardinal? = nil,
        omitting omission: Sequence.Omission = .nothing
    ) {
        self.init(base: base, limit: limit, omitting: omission, where: { $0 == separator })
    }
}

extension Collection.Split {
    @inlinable
    func piece(from lower: Base.Index, after splits: Int) -> Index {
        let rest = base[lower...]
        let whole = splits == limit
        let first = whole || omission == .nothing ? lower : rest.firstIndex { !separates($0) } ?? rest.endIndex
        guard omission == .nothing || first < rest.endIndex else { return .end }
        let upper = whole ? nil : rest[first...].firstIndex(where: separates)
        return Index(place: Collection.Place(first..<(upper ?? rest.endIndex)), splits: splits)
    }
}

extension Collection.Split: Swift::Collection {
    @inlinable
    public var startIndex: Index { start }

    @inlinable
    public var endIndex: Index { .end }

    @inlinable
    public subscript(position: Index) -> Base.SubSequence {
        guard let range = position.place.range else { preconditionFailure() }
        return base[range]
    }

    @inlinable
    public func index(after i: Index) -> Index {
        guard let range = i.place.range else { preconditionFailure() }
        guard range.upperBound < base.endIndex else { return .end }
        return piece(from: base.index(after: range.upperBound), after: i.splits + 1)
    }
}

extension Collection.Split: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Index) -> Index {
        precondition(i > startIndex)
        if i == endIndex, limit != nil { return last }
        let bound = i.place.range.map { base.index(before: $0.lowerBound) } ?? base.endIndex
        let last = omission == .nothing ? nil : base[..<bound].lastIndex { !separates($0) }
        let upper = last.map { base.index(after: $0) } ?? bound
        let separator = base[..<upper].lastIndex(where: separates)
        let lower = separator.map { base.index(after: $0) } ?? base.startIndex
        return Index(place: Collection.Place(lower..<upper), splits: i.splits - 1)
    }

    @inlinable
    var last: Index {
        var last = startIndex
        var next = index(after: last)
        while next < endIndex {
            last = next
            next = index(after: last)
        }
        return last
    }
}
