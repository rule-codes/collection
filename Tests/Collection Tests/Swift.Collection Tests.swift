import Collection
import Testing

enum `Swift.Collection Tests` {}

extension `Swift.Collection Tests` {
    @Suite
    struct `Collections search for subsequences` {

        @Test
        func `firstIndex of a subsequence returns its first position`() {
            #expect([1, 2, 3, 3, 4].firstIndex(of: [3, 4]) == 3)
            #expect([1, 2, 1, 2, 3].firstIndex(of: [1, 2]) == 0)
        }

        @Test
        func `firstIndex of an empty subsequence returns the start index`() {
            #expect([1, 2].firstIndex(of: [Int]()) == 0)
        }

        @Test
        func `firstIndex of a subsequence longer than the collection returns nil`() {
            #expect([1].firstIndex(of: [1, 2]) == nil)
        }

        @Test
        func `firstIndex of an absent subsequence returns nil`() {
            #expect([1, 2, 3].firstIndex(of: [2, 4]) == nil)
        }

        @Test
        func `a collection starts with itself`() {
            #expect([1, 2].firstIndex(of: [1, 2]) == 0)
        }

        @Test
        func `a collection that moves only forwards is searched`() {
            let base: Set = [1, 2, 3, 4]
            let last = Array(Array(base).suffix(2))

            #expect(base.firstIndex(of: last) == base.index(base.startIndex, offsetBy: 2))
            #expect(base.firstIndex(of: [5, 6]) == nil)
        }
    }
}
