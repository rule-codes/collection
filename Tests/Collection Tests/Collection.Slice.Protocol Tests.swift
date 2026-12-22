import Collection
import Index
import Iterator
import Ordinal
import Testing

@Suite
struct `Collection.Slice.Protocol Tests` {

    @Test
    func `A slice that cannot be copied narrows from either side`() {
        let window = Window([1, 2, 3, 4], bounds: 0..<4)
        #expect(window[1...].total == 9)
        #expect(window[..<3].total == 6)
        #expect(window[1...][..<3].total == 5)
    }
}

private struct Window: ~Copyable {
    let elements: [Int]
    let bounds: Range<Int>

    init(_ elements: [Int], bounds: Range<Int>) {
        self.elements = elements
        self.bounds = bounds
    }

    var total: Int { elements[bounds].reduce(0, +) }
}

extension Window: Collection.Slice.`Protocol` {
    typealias Element = Int
    typealias Iterator = Iterator::Iterator.Chunk<Int>

    var startIndex: Int { bounds.lowerBound }
    var endIndex: Int { bounds.upperBound }

    subscript(position: Int) -> Int { elements[position] }

    subscript(bounds: Range<Int>) -> Self { Self(elements, bounds: bounds) }

    func index(after index: Int) -> Int { index + 1 }

    @_lifetime(borrow self)
    borrowing func makeIterator() -> Iterator::Iterator.Chunk<Int> {
        Iterator::Iterator.Chunk(elements.span.extracting(bounds))
    }
}
