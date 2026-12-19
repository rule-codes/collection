import Collection
import Index
import Ordinal
import Testing

@Suite
struct `Collection.Slice.Bounded Tests` {

    static func index(_ offset: UInt) -> Index::Index<UInt8> {
        Index::Index<UInt8>(_unchecked: Ordinal::Ordinal(offset))
    }

    static func elements(of slice: Collection.Slice.Bounded<UInt8>) -> [UInt8] {
        var result: [UInt8] = []
        var position = slice.startIndex
        while position < slice.endIndex {
            result.append(slice[position])
            position = slice.index(after: position)
        }
        return result
    }

    @Test
    func `A slice over an array holds every element`() {
        let slice = Collection.Slice.Bounded<UInt8>([1, 2, 3, 4])
        #expect(Self.elements(of: slice) == [1, 2, 3, 4])
        #expect(slice.count == Index::Index<UInt8>.Count(_unchecked: 4))
    }

    @Test
    func `Slicing narrows the bounds and keeps the indices`() {
        let slice = Collection.Slice.Bounded<UInt8>([1, 2, 3, 4, 5])
        let middle = slice[Self.index(1)..<Self.index(4)]
        #expect(Self.elements(of: middle) == [2, 3, 4])
        #expect(middle.startIndex == Self.index(1))
        #expect(middle[Self.index(2)] == 3)
        #expect(Self.elements(of: middle[Self.index(2)...]) == [3, 4])
        #expect(Self.elements(of: middle[..<Self.index(2)]) == [2])
    }

    @Test
    func `An empty slice is empty`() {
        let slice = Collection.Slice.Bounded<UInt8>([])
        #expect(slice.isEmpty)
        #expect(Self.elements(of: slice).isEmpty)
    }
}
