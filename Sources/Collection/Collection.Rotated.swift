public import Cardinal
public import Index
public import Ordinal
public import Tagged

public struct __CollectionRotated<Base: RandomAccessCollection>: RandomAccessCollection {
    @usableFromInline
    let base: Base

    @usableFromInline
    let _offset: Index::Index<Base.Element>.Offset

    @usableFromInline
    let _count: Index::Index<Base.Element>.Count

    @inlinable
    public init(base: Base, startOffset: Index::Index<Base.Element>.Offset) {
        self.base = base
        let count = base.count
        self._count = Index::Index<Base.Element>.Count(_unchecked: Cardinal(UInt(count)))

        if base.isEmpty {
            self._offset = .zero
        } else {

            let remainder = startOffset.difference.magnitude.value.rawValue % UInt(count)
            let normalized =
                startOffset.difference.polarity == .negative && remainder != 0
                ? UInt(count) - remainder : remainder
            self._offset = Index::Index<Base.Element>.Offset(exactly: Int(normalized))
        }
    }
}

extension Collection.Rotated {

    @inlinable
    public var startIndex: Index::Index<Base.Element> { .zero }

    @inlinable
    public var endIndex: Index::Index<Base.Element> { _count.map(Ordinal.init) }

    @inlinable
    public func index(after i: Index::Index<Base.Element>) -> Index::Index<Base.Element> {
        precondition(i < endIndex, "Cannot advance past endIndex")
        return i.successor.saturating()
    }

    @inlinable
    public func index(before i: Index::Index<Base.Element>) -> Index::Index<Base.Element> {
        precondition(i > startIndex, "Cannot move before startIndex")
        do throws(Ordinal.Error) {
            return try i.predecessor.exact()
        } catch {
            preconditionFailure("Cannot move before startIndex")
        }
    }

    @inlinable
    public func index(_ i: Index::Index<Base.Element>, offsetBy distance: Int) -> Index::Index<Base.Element> {
        let result: Index::Index<Base.Element>
        do throws(Ordinal.Error) {
            result = try i + Index::Index<Base.Element>.Offset(exactly: distance)
        } catch {
            preconditionFailure("Index offset out of bounds")
        }
        precondition(result <= endIndex, "Index offset out of bounds")
        return result
    }

    @inlinable
    public func distance(from start: Index::Index<Base.Element>, to end: Index::Index<Base.Element>) -> Int {
        guard let distance = Int(exactly: (end - start).difference) else {
            preconditionFailure("The distance between the indices does not fit in Int")
        }
        return distance
    }

    @inlinable
    public subscript(position: Index::Index<Base.Element>) -> Base.Element {
        precondition(position < endIndex, "Index out of range")
        let physicalIndex: Index::Index<Base.Element>
        do throws(Ordinal.Error) {
            physicalIndex = try (position + _offset) % _count
        } catch {
            preconditionFailure("Index out of range")
        }
        return base[
            base.index(base.startIndex, offsetBy: Int(bitPattern: physicalIndex.position.rawValue))
        ]
    }
}

extension Collection {

    public typealias Rotated<Base: RandomAccessCollection> = __CollectionRotated<Base>
}

extension Collection.Rotated: Swift::Sendable where Base: Swift::Sendable {}
