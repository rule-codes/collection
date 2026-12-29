extension Collection.Combinations {
    public struct Iterator {
        @usableFromInline
        let view: Collection.Combinations<Base>

        @usableFromInline
        var size: UInt

        @usableFromInline
        var length: Int?

        @usableFromInline
        var slots: [(index: Base.Index, position: Int)]?

        @inlinable
        init(_ view: Collection.Combinations<Base>) {
            self.view = view
            self.size = view.sizes.lowerBound
            self.length = nil
            self.slots = nil
        }
    }
}

extension Collection.Combinations.Iterator: Swift::IteratorProtocol {
    @inlinable
    public mutating func next() -> [Base.Element]? {
        if !advance() {
            guard size < view.sizes.upperBound else { return nil }
            var fresh = slots.take() ?? view.base.indices.map { (index: $0, position: 0) }
            let count = Int(clamping: size)
            for offset in 0..<count { fresh[offset].position = offset }
            slots = fresh
            length = count
            size += 1
        }
        guard let length, let slots else { return nil }
        return (0..<length).map { view.base[slots[slots[$0].position].index] }
    }

    @inlinable
    mutating func advance() -> Bool {
        guard let length, var current = slots.take() else { return false }
        let spare = view.available - length
        guard let slot = (0..<length).last(where: { current[$0].position < spare + $0 }) else {
            slots = current
            return false
        }
        var position = current[slot].position
        for later in slot..<length {
            position += 1
            current[later].position = position
        }
        slots = current
        return true
    }
}

extension Collection.Combinations.Iterator: Swift::Sendable
where Base: Swift::Sendable, Base.Index: Swift::Sendable {}
