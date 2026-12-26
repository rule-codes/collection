public import Cardinal

extension Collection {
    public struct Windows<Base: Swift::Collection> {
        @usableFromInline
        let base: Base

        @usableFromInline
        let size: Int

        public let startIndex: Collection.Place<Base.Index>

        @inlinable
        public init?(base: Base, size: Cardinal) {
            guard size > .zero else { return nil }
            self.base = base
            self.size = Int(clamping: size)
            self.startIndex = Collection.Place(
                base.index(base.startIndex, offsetBy: self.size, limitedBy: base.endIndex)
                    .map { base.startIndex..<$0 }
            )
        }
    }
}

extension Collection.Windows: Swift::Collection {
    @inlinable
    public var endIndex: Collection.Place<Base.Index> { .end }

    @inlinable
    public subscript(position: Collection.Place<Base.Index>) -> Base.SubSequence {
        guard let range = position.range else { preconditionFailure() }
        return base[range]
    }

    @inlinable
    public func index(after i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        guard let range = i.range else { preconditionFailure() }
        guard range.upperBound < base.endIndex else { return .end }
        return Collection.Place(base.index(after: range.lowerBound)..<base.index(after: range.upperBound))
    }

    @inlinable
    public func index(_ i: Collection.Place<Base.Index>, offsetBy distance: Int) -> Collection.Place<Base.Index> {
        guard distance > .zero, let range = i.range else { return moved(i, by: distance) }
        if let upper = base.index(range.upperBound, offsetBy: distance, limitedBy: base.endIndex) {
            return Collection.Place(base.index(range.lowerBound, offsetBy: distance)..<upper)
        }
        precondition(distance == steps(from: i, to: .end))
        return .end
    }

    @inlinable
    public func index(
        _ i: Collection.Place<Base.Index>,
        offsetBy distance: Int,
        limitedBy limit: Collection.Place<Base.Index>
    ) -> Collection.Place<Base.Index>? {
        guard distance > .zero, let range = i.range else { return moved(i, by: distance, until: limit) }
        guard limit >= i else { return index(i, offsetBy: distance) }
        let bound = limit.range?.upperBound ?? base.endIndex
        if let upper = base.index(range.upperBound, offsetBy: distance, limitedBy: bound) {
            return Collection.Place(base.index(range.lowerBound, offsetBy: distance)..<upper)
        }
        return limit.range == nil && distance == steps(from: i, to: .end) ? .end : nil
    }

    @inlinable
    public func distance(from start: Collection.Place<Base.Index>, to end: Collection.Place<Base.Index>) -> Int {
        steps(from: start, to: end)
    }
}

extension Collection.Windows: Collection.Positioned {
    @inlinable
    func steps(from start: Collection.Place<Base.Index>, to end: Collection.Place<Base.Index>) -> Int {
        switch (start.range, end.range) {
        case (let first?, let last?): base.distance(from: first.lowerBound, to: last.lowerBound)
        case (let first?, nil): base.distance(from: first.upperBound, to: base.endIndex) + 1
        case (nil, let last?): -(base.distance(from: last.upperBound, to: base.endIndex) + 1)
        case (nil, nil): .zero
        }
    }

    @inlinable
    func position(of i: Collection.Place<Base.Index>) -> Int {
        i.range.map { base.distance(from: base.startIndex, to: $0.lowerBound) }
            ?? (startIndex == .end ? .zero : base.count - size + 1)
    }

    @inlinable
    func index(at position: Int) -> Collection.Place<Base.Index> {
        let lower = base.index(base.startIndex, offsetBy: position)
        return Collection.Place(lower..<base.index(lower, offsetBy: size))
    }
}

extension Collection.Windows: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Collection.Place<Base.Index>) -> Collection.Place<Base.Index> {
        precondition(i > startIndex)
        guard let range = i.range else {
            return Collection.Place(base.index(base.endIndex, offsetBy: -size)..<base.endIndex)
        }
        return Collection.Place(base.index(before: range.lowerBound)..<base.index(before: range.upperBound))
    }
}

extension Collection.Windows: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension Collection.Windows: Swift::Sendable where Base: Swift::Sendable, Base.Index: Swift::Sendable {}
