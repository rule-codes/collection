public import Cardinal

extension Collection {
    public struct Strided<Base: Swift::Collection> {
        @usableFromInline
        let base: Base

        @usableFromInline
        let step: Int

        @inlinable
        public init?(base: Base, step: Cardinal) {
            guard step > .zero else { return nil }
            self.base = base
            self.step = Swift::max(Int(clamping: step), 1)
        }
    }
}

extension Collection.Strided {
    @inlinable
    func advanced(_ i: Base.Index, by distance: Int, until limit: Base.Index) -> Base.Index? {
        let jump = distance.multipliedReportingOverflow(by: step)
        if !jump.overflow, let target = base.index(i, offsetBy: jump.partialValue, limitedBy: limit) {
            return target
        }
        return distance == steps(from: i, to: limit) ? limit : nil
    }
}

extension Collection.Strided: Swift::Collection {
    @inlinable
    public var startIndex: Base.Index { base.startIndex }

    @inlinable
    public var endIndex: Base.Index { base.endIndex }

    @inlinable
    public subscript(position: Base.Index) -> Base.Element { base[position] }

    @inlinable
    public func index(after i: Base.Index) -> Base.Index {
        precondition(i < endIndex)
        return base.index(i, offsetBy: step, limitedBy: endIndex) ?? endIndex
    }

    @inlinable
    public func index(_ i: Base.Index, offsetBy distance: Int) -> Base.Index {
        guard distance > .zero else { return moved(i, by: distance) }
        guard let target = advanced(i, by: distance, until: endIndex) else { preconditionFailure() }
        return target
    }

    @inlinable
    public func index(_ i: Base.Index, offsetBy distance: Int, limitedBy limit: Base.Index) -> Base.Index? {
        guard distance > .zero else { return moved(i, by: distance, until: limit) }
        guard limit >= i else { return index(i, offsetBy: distance) }
        return advanced(i, by: distance, until: limit)
    }

    @inlinable
    public func distance(from start: Base.Index, to end: Base.Index) -> Int {
        steps(from: start, to: end)
    }
}

extension Collection.Strided: Collection.Positioned {
    @inlinable
    func steps(from start: Base.Index, to end: Base.Index) -> Int {
        let split = base.distance(from: start, to: end).quotientAndRemainder(dividingBy: step)
        return split.quotient + split.remainder.signum()
    }

    @inlinable
    func position(of i: Base.Index) -> Int {
        let split = base.distance(from: startIndex, to: i).quotientAndRemainder(dividingBy: step)
        return split.remainder == .zero ? split.quotient : split.quotient + 1
    }

    @inlinable
    func index(at position: Int) -> Base.Index {
        base.index(startIndex, offsetBy: position * step)
    }
}

extension Collection.Strided: Swift::BidirectionalCollection where Base: Swift::BidirectionalCollection {
    @inlinable
    public func index(before i: Base.Index) -> Base.Index {
        precondition(i > startIndex)
        return i < endIndex ? base.index(i, offsetBy: -step) : moved(i, by: -1)
    }
}

extension Collection.Strided: Swift::RandomAccessCollection where Base: Swift::RandomAccessCollection {}

extension Collection.Strided: Swift::Sendable where Base: Swift::Sendable {}

extension Collection.Strided: Swift.Equatable where Base: Swift.Equatable {}
extension Collection.Strided: Swift.Hashable where Base: Swift.Hashable {}
