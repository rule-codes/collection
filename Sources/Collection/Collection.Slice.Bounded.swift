extension Collection.Slice {

    public struct Bounded<Element> {
        @usableFromInline
        let _elements: [Element]

        @usableFromInline
        let _start: Index::Index<Element>

        @usableFromInline
        let _end: Index::Index<Element>

        @inlinable
        init(_elements: [Element], start: Index::Index<Element>, end: Index::Index<Element>) {
            self._elements = _elements
            self._start = start
            self._end = end
        }

        @inlinable
        public init(_ elements: [Element]) {
            self.init(
                _elements: elements,
                start: .zero,
                end: Index::Index<Element>(_unchecked: Ordinal::Ordinal(UInt(elements.count)))
            )
        }
    }
}

extension Collection.Slice.Bounded: Sendable where Element: Sendable {}

extension Collection.Slice.Bounded: Collection.`Protocol` {

    @inlinable
    public var startIndex: Index::Index<Element> { _start }

    @inlinable
    public var endIndex: Index::Index<Element> { _end }

    @inlinable
    public subscript(_ position: Index::Index<Element>) -> Element {
        precondition(position >= _start && position < _end)
        return _elements[Int(bitPattern: position.position)]
    }

    @inlinable
    public func index(after i: Index::Index<Element>) -> Index::Index<Element> {
        i.successor.saturating()
    }

    @inlinable
    @_lifetime(borrow self)
    public borrowing func makeIterator() -> Iterator::Iterator.Chunk<Element> {
        Iterator::Iterator.Chunk(
            _elements.span.extracting(Int(bitPattern: _start.position)..<Int(bitPattern: _end.position))
        )
    }
}

extension Collection.Slice.Bounded: Collection.Slice.`Protocol` {

    @inlinable
    public subscript(bounds: Range<Index::Index<Element>>) -> Self {
        precondition(bounds.lowerBound >= _start && bounds.upperBound <= _end)
        return Self(_elements: _elements, start: bounds.lowerBound, end: bounds.upperBound)
    }
}

extension Collection.Slice.Bounded {

    @usableFromInline
    var visible: ArraySlice<Element> {
        _elements[Int(bitPattern: _start.position)..<Int(bitPattern: _end.position)]
    }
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
