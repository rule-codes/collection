import Collection
import Collection_Test_Support
import Index
import Iterator
import Ordinal
import Testing

private struct Numbers {
    let elements: [Int]
    let overshoot: Int
    let misplaced: Bool

    init(_ elements: [Int], overshoot: Int = 0, misplaced: Bool = false) {
        self.elements = elements
        self.overshoot = overshoot
        self.misplaced = misplaced
    }
}

extension Numbers: Collection.Access.Random {
    typealias Element = Int
    typealias Iterator = Iterator::Iterator.Chunk<Int>

    var startIndex: Int { 0 }
    var endIndex: Int { elements.count }

    subscript(position: Int) -> Int { elements[position] }

    func index(after index: Int) -> Int { index + 1 + overshoot }

    func index(before index: Int) -> Int { misplaced ? 0 : index - 1 }

    @_lifetime(borrow self)
    borrowing func makeIterator() -> Iterator::Iterator.Chunk<Int> {
        Iterator::Iterator.Chunk(elements.span)
    }
}

private struct Restarting {
    let elements: [Int]
    let bounds: Range<Int>
}

extension Restarting: Collection.Slice.`Protocol` {
    typealias Element = Int
    typealias Iterator = Iterator::Iterator.Chunk<Int>

    var startIndex: Int { 0 }
    var endIndex: Int { bounds.count }

    subscript(position: Int) -> Int { elements[bounds.lowerBound + position] }

    subscript(range: Range<Int>) -> Self {
        Self(elements: elements, bounds: (bounds.lowerBound + range.lowerBound)..<(bounds.lowerBound + range.upperBound))
    }

    func index(after index: Int) -> Int { index + 1 }

    @_lifetime(borrow self)
    borrowing func makeIterator() -> Iterator::Iterator.Chunk<Int> {
        Iterator::Iterator.Chunk(elements.span.extracting(bounds))
    }
}

@Suite
struct `Collection.Laws Tests` {
    @Test
    func `the positions, reversal, access and slicing laws hold for sound collections`() {
        let numbers = Numbers([3, 1, 4])
        #expect(Collection.Laws.positions(numbers))
        #expect(Collection.Laws.reversal(numbers))
        #expect(Collection.Laws.access(numbers))
        #expect(Collection.Laws.slicing(Collection.Slice.Bounded([3, 1, 4])))
    }

    @Test
    func `a broken move or slice breaks a law`() {
        #expect(!Collection.Laws.positions(Numbers([3, 1, 4], overshoot: 1)))
        #expect(!Collection.Laws.reversal(Numbers([3, 1, 4], misplaced: true)))
        #expect(!Collection.Laws.access(Numbers([3, 1, 4], overshoot: 1)))
        #expect(!Collection.Laws.slicing(Restarting(elements: [3, 1, 4], bounds: 0..<3)))
    }
}
