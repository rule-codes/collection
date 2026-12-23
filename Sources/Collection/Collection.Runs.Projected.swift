extension Collection.Runs {
    public struct Projected<Value: Swift::Equatable> {
        @usableFromInline
        let runs: Collection.Runs<Base>

        @usableFromInline
        let project: (Base.Element) -> Value

        @inlinable
        public init(base: Base, by project: @escaping (Base.Element) -> Value) {
            self.runs = Collection.Runs(base: base, where: { project($0) == project($1) })
            self.project = project
        }
    }
}

extension Collection.Runs.Projected: Swift::Collection {
    @inlinable
    public var startIndex: Collection.Place<Base.Index> { runs.startIndex }

    @inlinable
    public var endIndex: Collection.Place<Base.Index> { runs.endIndex }

    @inlinable
    public subscript(position: Collection.Place<Base.Index>) -> (value: Value, run: Base.SubSequence) {
        let run = runs[position]
        return (project(run[run.startIndex]), run)
    }

    @inlinable
    public func index(after i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        runs.index(after: i)
    }
}

extension Collection.Runs.Projected: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        runs.index(before: i)
    }
}
