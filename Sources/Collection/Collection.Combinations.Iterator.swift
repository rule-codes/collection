extension Collection.Combinations {
    public struct Iterator {
        @usableFromInline
        let view: Collection.Combinations<Base>

        @usableFromInline
        var size: Int

        @usableFromInline
        var positions: [Int]?

        @inlinable
        init(_ view: Collection.Combinations<Base>) {
            self.view = view
            self.size = view.sizes.lowerBound
            self.positions = nil
        }
    }
}

extension Collection.Combinations.Iterator: Swift::IteratorProtocol {
    @inlinable
    public mutating func next() -> [Base.Element]? {
        guard size < view.sizes.upperBound else { return nil }
        if !advance() {
            if positions != nil { size += 1 }
            guard size < view.sizes.upperBound else { return nil }
            positions = Swift::Array(0..<size)
        }
        return positions?.map { view.base[view.indices[$0]] }
    }

    @inlinable
    mutating func advance() -> Bool {
        guard var current = positions else { return false }
        let spare = view.indices.count - current.count
        guard let slot = current.indices.last(where: { current[$0] < spare + $0 }) else {
            return false
        }
        var position = current[slot]
        for later in current.indices[slot...] {
            position += 1
            current[later] = position
        }
        positions = current
        return true
    }
}

extension Collection.Combinations.Iterator: Swift::Sendable
where Base: Swift::Sendable, Base.Index: Swift::Sendable {}
