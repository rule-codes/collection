import Collection
import Testing

enum `Swift.Collection Tests` {}

extension `Swift.Collection Tests` {
    @Suite
    struct `Collections trim elements and search for subsequences` {

        @Test
        func `trimming with a set removes matching elements from both ends`() {
            #expect([0, 1, 2, 0].trimming([0]).elementsEqual([1, 2]))
        }

        @Test
        func `trimming with a set keeps interior matching elements`() {
            #expect([0, 1, 0, 2, 0].trimming([0]).elementsEqual([1, 0, 2]))
        }

        @Test
        func `trimming with a predicate matches the set form`() {
            let values = [9, 5, 1, 2, 5, 9]
            let set: Set<Int> = [5, 9]
            #expect(values.trimming(set).elementsEqual(values.trimming(where: set.contains)))
            #expect(values.trimming(set).elementsEqual([1, 2]))
        }

        @Test
        func `trimming an empty collection yields an empty subsequence`() {
            #expect([Int]().trimming([0]).isEmpty)
        }

        @Test
        func `trimming a collection of only matching elements yields an empty subsequence`() {
            #expect([0, 0, 0].trimming([0]).isEmpty)
        }

        @Test
        func `trimming with an empty set changes nothing`() {
            #expect([1, 2].trimming(Set<Int>()).elementsEqual([1, 2]))
        }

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
    }
}
