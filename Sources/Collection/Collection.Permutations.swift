public import Cardinal

extension Collection {
    public struct Permutations<Base: Swift::Collection> {
        @usableFromInline
        let base: Base

        @usableFromInline
        let indices: [Base.Index]

        @usableFromInline
        let length: Int

        @usableFromInline
        let twins: [Int?]?

        @inlinable
        init(base: Base, indices: [Base.Index], length: Int, twins: [Int?]?) {
            self.base = base
            self.indices = indices
            self.length = length
            self.twins = twins
        }
    }
}

extension Collection.Permutations {
    @inlinable
    public init(base: Base) {
        let indices = Swift::Array(base.indices)
        self.init(base: base, indices: indices, length: indices.count, twins: nil)
    }

    @inlinable
    public init(base: Base, length: Cardinal) {
        self.init(
            base: base,
            indices: Swift::Array(base.indices),
            length: Int(clamping: length),
            twins: nil
        )
    }

    @inlinable
    public var total: Cardinal? {
        guard length <= indices.count else { return .zero }
        guard let twins else {
            return Collection.Counting.arrangements(of: length, from: indices.count)
                .map { Cardinal($0) }
        }
        var roots: [Int] = []
        roots.reserveCapacity(twins.count)
        var groups = [Int](repeating: .zero, count: twins.count)
        for (position, twin) in twins.enumerated() {
            let root = twin.map { roots[$0] } ?? position
            roots.append(root)
            groups[root] += 1
        }
        return Collection.Counting.arrangements(of: length, groups: groups.filter { $0 > .zero })
            .map { Cardinal($0) }
    }
}

extension Collection.Permutations where Base.Element: Swift::Equatable {
    @inlinable
    public init(distinct base: Base) {
        let indices = Swift::Array(base.indices)
        self.init(
            base: base,
            indices: indices,
            length: indices.count,
            twins: Self.twins(in: base, at: indices)
        )
    }

    @inlinable
    public init(distinct base: Base, length: Cardinal) {
        let indices = Swift::Array(base.indices)
        self.init(
            base: base,
            indices: indices,
            length: Int(clamping: length),
            twins: Self.twins(in: base, at: indices)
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
