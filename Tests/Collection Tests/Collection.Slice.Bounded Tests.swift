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

    @Test
    func `The first element of a slice is the one at its start`() {
        let slice = Collection.Slice.Bounded<UInt8>([1, 2, 3])
        #expect(slice[Self.index(1)...].first == 2)
        #expect(slice[Self.index(3)...].first == nil)
    }

    @Test
    func `Advancing an index in place moves it to the next element`() {
        let slice = Collection.Slice.Bounded<UInt8>([1, 2, 3])
        var position = slice.startIndex
        slice.formIndex(after: &position)
        #expect(slice[position] == 2)
    }

    @Test
    func `A visit of a narrowed slice passes only its own elements`() {
        let slice = Collection.Slice.Bounded<UInt8>([1, 2, 3, 4, 5])
        var visited: [UInt8] = []
        slice[Self.index(1)..<Self.index(4)].forEach { visited.append($0) }
        #expect(visited == [2, 3, 4])
    }

    @Test
    func `Slices are equal and hash alike when their own elements are`() {
        let range = Self.index(1)..<Self.index(3)
        let one = Collection.Slice.Bounded<UInt8>([1, 2, 3, 4])[range]
        let other = Collection.Slice.Bounded<UInt8>([9, 2, 3])[range]
        #expect(one == other)
        #expect(Swift.Set([one, other]).count == 1)
        #expect(one != Collection.Slice.Bounded<UInt8>([1, 2, 4])[range])
    }
}

extension `Collection.Slice.Bounded Tests` {
    @Test
    func `an element outside the bounds of a slice stops`() async {
        await #expect(processExitsWith: .failure) {
            let slice = Collection.Slice.Bounded<UInt8>([1, 2, 3])[..<`Collection.Slice.Bounded Tests`.index(2)]
            _ = slice[slice.endIndex]
        }
    }

    @Test
    func `a slice past either end of a slice stops`() async {
        await #expect(processExitsWith: .failure) {
            let slice = Collection.Slice.Bounded<UInt8>([1, 2, 3])[..<`Collection.Slice.Bounded Tests`.index(2)]
            _ = slice[slice.startIndex..<`Collection.Slice.Bounded Tests`.index(3)]
        }
        await #expect(processExitsWith: .failure) {
            let slice = Collection.Slice.Bounded<UInt8>([1, 2, 3])[`Collection.Slice.Bounded Tests`.index(1)...]
            _ = slice[`Collection.Slice.Bounded Tests`.index(0)..<slice.endIndex]
        }
    }

    @Test
    func `a slice from past the end, or up to before the start, stops`() async {
        await #expect(processExitsWith: .failure) {
            let slice = Collection.Slice.Bounded<UInt8>([1, 2, 3])
            _ = slice[`Collection.Slice.Bounded Tests`.index(4)...]
        }
        await #expect(processExitsWith: .failure) {
            let slice = Collection.Slice.Bounded<UInt8>([1, 2, 3])[`Collection.Slice.Bounded Tests`.index(1)...]
            _ = slice[..<`Collection.Slice.Bounded Tests`.index(0)]
        }
    }
}
