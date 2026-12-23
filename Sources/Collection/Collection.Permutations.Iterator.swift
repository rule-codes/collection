extension Collection.Permutations {
    public struct Iterator {
        @usableFromInline
        let view: Collection.Permutations<Base>

        @usableFromInline
        var positions: [Int]

        @usableFromInline
        var used: [Bool]

        @usableFromInline
        var started: Bool

        @usableFromInline
        var finished: Bool

        @inlinable
        init(_ view: Collection.Permutations<Base>) {
            self.view = view
            let possible = view.length <= view.indices.count
            self.positions = []
            self.used = possible ? [Bool](repeating: false, count: view.indices.count) : []
            self.started = false
            self.finished = !possible
        }
    }
}

extension Collection.Permutations.Iterator: Swift::IteratorProtocol {
    @inlinable
    public mutating func next() -> [Base.Element]? {
        guard !finished else { return nil }
        if started {
            guard advance() else {
                finished = true
                return nil
            }
        } else {
            started = true
            fill()
        }
        return positions.map { view.base[view.indices[$0]] }
    }

    @inlinable
    func candidate(from lowest: Int) -> Int? {
        used.indices[lowest...].first { position in
            guard !used[position] else { return false }
            guard let twin = view.twins?[position] else { return true }
            return used[twin]
        }
    }

    @inlinable
    mutating func fill() {
        while positions.count < view.length, let position = candidate(from: .zero) {
            positions.append(position)
            used[position] = true
        }
    }

    @inlinable
    mutating func advance() -> Bool {
        while let last = positions.popLast() {
            used[last] = false
            if let position = candidate(from: last + 1) {
                positions.append(position)
                used[position] = true
                fill()
                return true
            }
        }
        return false
    }
}

extension Collection.Permutations.Iterator: Swift::Sendable
where Base: Swift::Sendable, Base.Index: Swift::Sendable {}
