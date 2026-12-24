public import Cardinal

extension Collection {
    public struct Permutations<Base: Swift::Collection> {
        @usableFromInline
        let base: Base

        @usableFromInline
        let indices: [Base.Index]

        @usableFromInline
        let lengths: Swift::Range<Int>

        @usableFromInline
        let twins: [Int?]?

        @inlinable
        init(base: Base, indices: [Base.Index], lengths: Swift::Range<Int>, twins: [Int?]?) {
            self.base = base
            self.indices = indices
            self.lengths = lengths
            self.twins = twins
        }
    }
}

extension Collection.Permutations {
    @inlinable
    public init(base: Base) {
        let indices = Swift::Array(base.indices)
        self.init(base: base, indices: indices, lengths: indices.count..<indices.count + 1, twins: nil)
    }

    @inlinable
    public init(base: Base, length: Cardinal) {
        self.init(base: base, lengths: length...length)
    }

    @inlinable
    public init(base: Base, lengths: Swift::ClosedRange<Cardinal>) {
        let indices = Swift::Array(base.indices)
        self.init(
            base: base,
            indices: indices,
            lengths: Collection.Counting.bounded(lengths, by: indices.count),
            twins: nil
        )
    }

    @inlinable
    public init(base: Base, lengths: Swift::Range<Cardinal>) {
        let indices = Swift::Array(base.indices)
        self.init(
            base: base,
            indices: indices,
            lengths: Collection.Counting.bounded(lengths, by: indices.count),
            twins: nil
        )
    }

    @inlinable
    public var total: Cardinal? {
        guard let twins else {
            return Collection.Counting.total(of: lengths) {
                Collection.Counting.arrangements(of: $0, from: indices.count)
            }
        }
        var roots: [Int] = []
        roots.reserveCapacity(twins.count)
        var groups = [Int](repeating: .zero, count: twins.count)
        for (position, twin) in twins.enumerated() {
            let root = twin.map { roots[$0] } ?? position
            roots.append(root)
            groups[root] += 1
        }
        let sizes = groups.filter { $0 > .zero }
        return Collection.Counting.total(of: lengths) {
            Collection.Counting.arrangements(of: $0, groups: sizes)
        }
    }
}

extension Collection.Permutations where Base.Element: Swift::Equatable {
    @inlinable
    public init(distinct base: Base) {
        self.init(distinct: Collection.Permutations(base: base))
    }

    @inlinable
    public init(distinct base: Base, length: Cardinal) {
        self.init(distinct: base, lengths: length...length)
    }

    @inlinable
    public init(distinct base: Base, lengths: Swift::ClosedRange<Cardinal>) {
        self.init(distinct: Collection.Permutations(base: base, lengths: lengths))
    }

    @inlinable
    public init(distinct base: Base, lengths: Swift::Range<Cardinal>) {
        self.init(distinct: Collection.Permutations(base: base, lengths: lengths))
    }

    @inlinable
    init(distinct view: Self) {
        self.init(
            base: view.base,
            indices: view.indices,
            lengths: view.lengths,
            twins: Self.twins(in: view.base, at: view.indices)
        )
    }

    @usableFromInline
    static func twins(in base: Base, at indices: [Base.Index]) -> [Int?] {
        indices.indices.map { position in
            indices[..<position].indices.last { base[indices[$0]] == base[indices[position]] }
        }
    }
}

extension Collection.Permutations: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(self)
    }
}

extension Collection.Permutations: Swift::Sendable
where Base: Swift::Sendable, Base.Index: Swift::Sendable {}
