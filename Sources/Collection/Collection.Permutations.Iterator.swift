extension Collection.Permutations {
    public struct Iterator {
        @usableFromInline
        let view: Collection.Permutations<Base>

        @usableFromInline
        var length: Int

        @usableFromInline
        var started: Bool

        @usableFromInline
        var slots: [Slot]

        @usableFromInline
        var filled: Int

        @inlinable
        init(_ view: Collection.Permutations<Base>) {
            self.view = view
            self.length = view.lengths.lowerBound
            self.started = false
            self.slots = []
            self.filled = .zero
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
        if started {
            if advance() {
                return slots[..<filled].map { transform(view.base[slots[$0.position].index]) }
            }
            length += 1
            guard length < view.lengths.upperBound else { return nil }
        }
        started = true
        return view.base.prefix(length).map(transform)
    }

    @inlinable
    func candidate(from lowest: Int) -> Int? {
        slots.indices[lowest...].first { position in
            guard !slots[position].isUsed else { return false }
            guard let twin = view.twins?[position] else { return true }
            return slots[twin].isUsed
        }
    }

    @inlinable
    mutating func place(_ position: Int) {
        slots[filled].position = position
        slots[position].isUsed = true
        filled += 1
    }

    @inlinable
    mutating func fill() {
        while filled < length, let position = candidate(from: .zero) {
            place(position)
        }
    }

    @inlinable
    mutating func advance() -> Bool {
        guard length > .zero, view.available > 1 else { return false }
        if slots.isEmpty { slots = view.base.indices.map(Slot.init(index:)) }
        if filled == .zero { fill() }
        while filled > .zero {
            filled -= 1
            let last = slots[filled].position
            slots[last].isUsed = false
            if let position = candidate(from: last + 1) {
                place(position)
                fill()
                return true
            }
        }
        return false
    }
}

extension Collection.Permutations.Iterator: Swift::Sendable
where Base: Swift::Sendable, Base.Index: Swift::Sendable {}
