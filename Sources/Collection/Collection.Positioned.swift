extension Collection {
    @usableFromInline
    protocol Positioned: Swift::Collection {
        func position(of i: Index) -> Int
        func index(at position: Int) -> Index
    }
}

extension Collection.Positioned {
    @inlinable
    func steps(from start: Index, to end: Index) -> Int {
        position(of: end) - position(of: start)
    }

    @inlinable
    func moved(_ i: Index, by distance: Int) -> Index {
        let target = position(of: i) + distance
        let last = position(of: endIndex)
        precondition(target >= .zero && target <= last)
        return target < last ? index(at: target) : endIndex
    }

    @inlinable
    func moved(_ i: Index, by distance: Int, until limit: Index) -> Index? {
        let room = steps(from: i, to: limit)
        let blocked = distance < .zero ? room <= .zero && distance < room : room >= .zero && distance > room
        return blocked ? nil : moved(i, by: distance)
    }
}
