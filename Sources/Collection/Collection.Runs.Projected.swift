extension Collection.Runs {
    public struct Projected<Value: Swift::Equatable> {
        @usableFromInline
        let base: Base

        @usableFromInline
        let project: (Base.Element) -> Value

        public let startIndex: Collection.Place<Base.Index>

        @inlinable
        public init(base: Base, by project: @escaping (Base.Element) -> Value) {
            self.base = base
            self.project = project
            self.startIndex = Self.run(in: base, from: base.startIndex, by: project)
        }
    }
}

extension Collection.Runs.Projected {
    @inlinable
    static func run(
        in base: Base,
        from lower: Base.Index,
        by project: (Base.Element) -> Value
    ) -> Collection.Place<Base.Index> {
        guard lower < base.endIndex else { return .end }
        let value = project(base[lower])
        var upper = base.index(after: lower)
        while upper < base.endIndex, project(base[upper]) == value {
            base.formIndex(after: &upper)
        }
        return Collection.Place(lower..<upper)
    }
}

extension Collection.Runs.Projected: Swift::Collection {
    @inlinable
    public var endIndex: Collection.Place<Base.Index> { .end }

    @inlinable
    public subscript(position: Collection.Place<Base.Index>) -> (value: Value, run: Base.SubSequence) {
        guard let range = position.range else { preconditionFailure() }
        return (project(base[range.lowerBound]), base[range])
    }

    @inlinable
    public func index(after i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        guard let range = i.range else { preconditionFailure() }
        return Self.run(in: base, from: range.upperBound, by: project)
    }
}

extension Collection.Runs.Projected: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        precondition(i > startIndex)
        let upper = i.range?.lowerBound ?? base.endIndex
        var lower = base.index(before: upper)
        let value = project(base[lower])
        while lower > base.startIndex {
            let previous = base.index(before: lower)
            guard project(base[previous]) == value else { break }
            lower = previous
        }
        return Collection.Place(lower..<upper)
    }
}
