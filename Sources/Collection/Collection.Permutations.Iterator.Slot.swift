extension Collection.Permutations.Iterator {
    @usableFromInline
    struct Slot {
        @usableFromInline
        let index: Base.Index

        @usableFromInline
        var isUsed: Bool

        @usableFromInline
        var position: Int

        @inlinable
        init(index: Base.Index) {
            self.index = index
            self.isUsed = false
            self.position = .zero
        }
    }
}

extension Collection.Permutations.Iterator.Slot: Swift::Sendable where Base.Index: Swift::Sendable {}
