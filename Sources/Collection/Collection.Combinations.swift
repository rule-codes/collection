public import Cardinal

extension Collection {
    public struct Combinations<Base: Swift::Collection> {
        @usableFromInline
        let base: Base

        @usableFromInline
        let indices: [Base.Index]

        @usableFromInline
        let sizes: Swift::Range<Int>

        @inlinable
        init(base: Base, lower: Int, upper: Int) {
            self.base = base
            self.indices = Swift::Array(base.indices)
            let limit = indices.count + 1
            let bounded = Swift::min(upper, limit)
            self.sizes = Swift::min(lower, bounded)..<bounded
        }
    }
}

extension Collection.Combinations {
    @inlinable
    public init(base: Base, size: Cardinal) {
        self.init(base: base, sizes: size...size)
    }

    @inlinable
    public init(base: Base, sizes: Swift::ClosedRange<Cardinal>) {
        let highest = Int(clamping: sizes.upperBound)
        self.init(
            base: base,
            lower: Int(clamping: sizes.lowerBound),
            upper: highest == .max ? highest : highest + 1
        )
    }

    @inlinable
    public init(base: Base, sizes: Swift::Range<Cardinal>) {
        self.init(
            base: base,
            lower: Int(clamping: sizes.lowerBound),
            upper: Int(clamping: sizes.upperBound)
        )
    }

    @inlinable
    public var total: Cardinal? {
        var sum: UInt = .zero
        for size in sizes {
            guard let choices = Collection.Counting.choices(of: size, from: indices.count)
            else { return nil }
            let next = sum.addingReportingOverflow(choices)
            guard !next.overflow else { return nil }
            sum = next.partialValue
        }
        return Cardinal(sum)
    }
}

extension Collection.Combinations: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(self)
    }
}

extension Collection.Combinations: Swift::Sendable
where Base: Swift::Sendable, Base.Index: Swift::Sendable {}
