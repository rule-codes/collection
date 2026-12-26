extension Collection.Permutations {
    public struct Iterator {
        @usableFromInline
        let view: Collection.Permutations<Base>

        @usableFromInline
        var length: Int

        @usableFromInline
        var positions: [Int]

        @usableFromInline
        var used: [Bool]

        @usableFromInline
        var started: Bool

        @usableFromInline
        var indices: [Base.Index]?

        @inlinable
        init(_ view: Collection.Permutations<Base>) {
            self.view = view
            self.length = view.lengths.lowerBound
            self.positions = []
            self.used = []
            self.started = false
            self.indices = nil
        }
    }
}

extension Collection.Permutations.Iterator: Swift::IteratorProtocol {
    @inlinable
    public mutating func next() -> [Base.Element]? {
        next { $0 }
    }

    @inlinable
    public mutating func next<Result>(mapping transform: (Base.Element) -> Result) -> [Result]? {
        guard length < view.lengths.upperBound else { return nil }
        if started, !advance() {
            length += 1
            started = false
            guard length < view.lengths.upperBound else { return nil }
        }
        if !started {
            started = true
            if used.isEmpty { used = [Bool](repeating: false, count: view.available) }
            fill()
        }
        let indices = indices ?? Swift::Array(view.base.indices)
        self.indices = indices
        return positions.map { transform(view.base[indices[$0]]) }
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
        while positions.count < length, let position = candidate(from: .zero) {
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
