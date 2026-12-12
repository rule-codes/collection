#if (os(macOS) || os(Linux)) && !DEBUG
    import Collection
    import Iterator

    struct Window: Collection.`Protocol`, Collection.Slice.`Protocol`, Collection.Remove.Last {
        typealias Element = Int
        typealias Index = Index::Index<Int>

        let elements: [Int]
        var startIndex: Index
        var endIndex: Index

        init(_ elements: [Int]) {
            self.elements = elements
            self.startIndex = .zero
            self.endIndex = Index(_unchecked: Ordinal(UInt(elements.count)))
        }

        init(_ elements: [Int], bounds: Range<Index>) {
            self.elements = elements
            self.startIndex = bounds.lowerBound
            self.endIndex = bounds.upperBound
        }

        subscript(position: Index) -> Int {
            elements[Int(bitPattern: position.underlying.rawValue)]
        }

        subscript(bounds: Range<Index>) -> Self {
            Self(elements, bounds: bounds)
        }

        func index(after i: Index) -> Index {
            i.successor.saturating()
        }

        @_lifetime(borrow self)
        borrowing func makeIterator() -> Iterator::Iterator.Chunk<Int> {
            let start = Int(bitPattern: startIndex.underlying.rawValue)
            let end = Int(bitPattern: endIndex.underlying.rawValue)
            return Iterator::Iterator.Chunk(elements.span.extracting(start..<end))
        }

        static func removeLast(_ base: inout Self) -> Int? {
            guard base.startIndex < base.endIndex else { return nil }
            let last = Index(_unchecked: Ordinal(base.endIndex.underlying.rawValue - 1))
            base.endIndex = last
            return base[last]
        }
    }
#endif
