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
        init(base: Base, indices: [Base.Index], sizes: Swift::Range<Int>) {
            self.base = base
            self.indices = indices
            self.sizes = sizes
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
        let indices = Swift::Array(base.indices)
        self.init(
            base: base,
            indices: indices,
            sizes: Collection.Counting.bounded(sizes, by: indices.count)
        )
    }

    @inlinable
    public init(base: Base, sizes: Swift::Range<Cardinal>) {
        let indices = Swift::Array(base.indices)
        self.init(
            base: base,
            indices: indices,
            sizes: Collection.Counting.bounded(sizes, by: indices.count)
        )
    }

    @inlinable
    public var total: Cardinal? {
        Collection.Counting.total(of: sizes) {
            Collection.Counting.choices(of: $0, from: indices.count)
        }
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
