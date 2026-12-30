public import Cardinal

extension Collection {
    public struct Permutations<Base: Swift::Collection> {
        @usableFromInline
        let base: Base

        @usableFromInline
        let available: Int

        @usableFromInline
        let lengths: Swift::Range<UInt>

        @usableFromInline
        let twins: [Int?]?

        @inlinable
        init(base: Base, available: Int, lengths: Swift::Range<UInt>, twins: [Int?]?) {
            self.base = base
            self.available = available
            self.lengths = lengths
            self.twins = twins
        }
    }
}

extension Collection.Permutations {
    @inlinable
    public init(base: Base) {
        let available = base.count
        self.init(
            base: base,
            available: available,
            lengths: available.magnitude..<available.magnitude + 1,
            twins: nil
        )
    }

    @inlinable
    public init(base: Base, length: Cardinal) {
        self.init(base: base, lengths: length...length)
    }

    @inlinable
    public init(base: Base, lengths: Swift::ClosedRange<Cardinal>) {
        let available = base.count
        self.init(
            base: base,
            available: available,
            lengths: Collection.Counting.bounded(lengths, by: available),
            twins: nil
        )
    }

    @inlinable
    public init(base: Base, lengths: Swift::Range<Cardinal>) {
        let available = base.count
        self.init(
            base: base,
            available: available,
            lengths: Collection.Counting.bounded(lengths, by: available),
            twins: nil
        )
    }

    @inlinable
    public var total: Cardinal? {
        guard let twins else {
            return Collection.Counting.total(of: lengths) {
                Collection.Counting.arrangements(of: $0, from: available.magnitude)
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
            available: view.available,
            lengths: view.lengths,
            twins: Self.twins(in: view.base)
        )
    }

    @inlinable
    static func twins(in base: Base) -> [Int?] {
        var twins: [Int?] = []
        twins.reserveCapacity(base.count)
        for (position, element) in base.enumerated() {
            var twin: Int?
            for (earlier, other) in base.prefix(position).enumerated() where other == element {
                twin = earlier
            }
            twins.append(twin)
        }
        return twins
    }
}

extension Collection.Permutations: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(self)
    }
}

extension Collection.Permutations: Swift::Sendable where Base: Swift::Sendable {}

extension Collection.Permutations: Swift.Equatable where Base: Swift.Equatable {}
extension Collection.Permutations: Swift.Hashable where Base: Swift.Hashable {}
