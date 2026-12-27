extension Collection.Slice {

    public struct Bounded<Element> {
        @usableFromInline
        let _elements: [Element]

        @usableFromInline
        let _bounds: Range<Index::Index<Element>>

        @inlinable
        init(_elements: [Element], bounds: Range<Index::Index<Element>>) {
            self._elements = _elements
            self._bounds = bounds
        }

        @inlinable
        public init(_ elements: [Element]) {
            self.init(
                _elements: elements,
                bounds: .zero..<Index::Index<Element>(_unchecked: Ordinal::Ordinal(UInt(elements.count)))
            )
        }
    }
}

extension Collection.Slice.Bounded: Sendable where Element: Sendable {}

extension Collection.Slice.Bounded: Collection.`Protocol` {

    @inlinable
    public var startIndex: Index::Index<Element> { _bounds.lowerBound }

    @inlinable
    public var endIndex: Index::Index<Element> { _bounds.upperBound }

    @inlinable
    public subscript(_ position: Index::Index<Element>) -> Element {
        precondition(_bounds.contains(position))
        return _elements[Int(bitPattern: position.position)]
    }

    @inlinable
    public func index(after i: Index::Index<Element>) -> Index::Index<Element> {
        i.successor.saturating()
    }

    @inlinable
    @_lifetime(borrow self)
    public borrowing func makeIterator() -> Iterator::Iterator.Chunk<Element> {
        Iterator::Iterator.Chunk(_elements.span.extracting(offsets))
    }
}

extension Collection.Slice.Bounded: Collection.Slice.`Protocol` {

    @inlinable
    public subscript(bounds: Range<Index::Index<Element>>) -> Self {
        precondition(bounds.lowerBound >= _bounds.lowerBound && bounds.upperBound <= _bounds.upperBound)
        return Self(_elements: _elements, bounds: bounds)
    }
}

extension Collection.Slice.Bounded {

    @usableFromInline
    var offsets: Range<Int> {
        Int(bitPattern: _bounds.lowerBound.position)..<Int(bitPattern: _bounds.upperBound.position)
    }

    @usableFromInline
    var visible: ArraySlice<Element> { _elements[offsets] }
}

extension Collection.Slice.Bounded: Swift.Equatable where Element: Swift.Equatable {

    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.visible == rhs.visible
    }
}

extension Collection.Slice.Bounded: Swift.Hashable where Element: Swift.Hashable {

    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(visible)
    }
}
