public import Cardinal

extension Collection {
    public struct Combinations<Base: Swift::Collection> {
        @usableFromInline
        let base: Base

        @usableFromInline
        let available: Int

        @usableFromInline
        let sizes: Swift::Range<UInt>

        @inlinable
        init(base: Base, available: Int, sizes: Swift::Range<UInt>) {
            self.base = base
            self.available = available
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
        let available = base.count
        self.init(
            base: base,
            available: available,
            sizes: Collection.Counting.bounded(sizes, by: available)
        )
    }

    @inlinable
    public init(base: Base, sizes: Swift::Range<Cardinal>) {
        let available = base.count
        self.init(
            base: base,
            available: available,
            sizes: Collection.Counting.bounded(sizes, by: available)
        )
    }

    @inlinable
    public var total: Cardinal? {
        Collection.Counting.total(of: sizes) {
            Collection.Counting.choices(of: $0, from: available.magnitude)
        }
    }
}

extension Collection.Combinations: Swift::Sequence {
    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(self)
    }
}

extension Collection.Combinations: Swift::Sendable where Base: Swift::Sendable {}

extension Collection.Combinations: Swift.Equatable where Base: Swift.Equatable {}
extension Collection.Combinations: Swift.Hashable where Base: Swift.Hashable {}
