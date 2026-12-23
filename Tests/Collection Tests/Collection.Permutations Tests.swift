import Cardinal
import Collection
import Testing

private func arrangements(_ available: Int, _ length: Int) -> Int {
    length == 0 ? 1 : available == 0 ? 0 : available * arrangements(available - 1, length - 1)
}

@Suite
struct `Collection.Permutations Tests` {}

extension `Collection.Permutations Tests` {
    @Test
    func `whole permutations are listed lexicographically`() {
        let view = Collection.Permutations(base: "abc")

        #expect(view.map { String($0) } == ["abc", "acb", "bac", "bca", "cab", "cba"])
        #expect(view.total == 6)
    }

    @Test
    func `counts follow the falling factorial and each result is new`() {
        for available in 0...5 {
            for length in 0...6 {
                let view = Collection.Permutations(base: 0..<available, length: Cardinal(UInt(length)))
                let results = Array(view)

                #expect(results.count == arrangements(available, length))
                #expect(view.total == Cardinal(UInt(arrangements(available, length))))
                #expect(Set(results).count == results.count)
                #expect(results == results.sorted { $0.lexicographicallyPrecedes($1) })
            }
        }
    }

    @Test
    func `equal elements stay apart by position`() {
        #expect(Array(Collection.Permutations(base: [7, 7])) == [[7, 7], [7, 7]])
    }

    @Test
    func `distinct permutations list each value sequence once in position order`() {
        let view = Collection.Permutations(distinct: [1, 2, 1])

        #expect(Array(view) == [[1, 2, 1], [1, 1, 2], [2, 1, 1]])
        #expect(view.total == 3)
    }

    @Test(arguments: [[Int](), [1], [1, 1, 1], [1, 2, 1, 2], [3, 1, 3, 2, 3]])
    func `distinct permutations are the first of each value sequence`(_ base: [Int]) {
        for length in 0...(base.count + 1) {
            var seen: Set<[Int]> = []
            let expected = Collection.Permutations(base: base, length: Cardinal(UInt(length)))
                .filter { seen.insert($0).inserted }
            let view = Collection.Permutations(distinct: base, length: Cardinal(UInt(length)))

            #expect(Array(view) == expected)
            #expect(view.total == Cardinal(UInt(expected.count)))
        }
    }

    @Test
    func `a total that does not fit is absent and the view still iterates`() {
        let view = Collection.Permutations(base: 0..<30)
        var iterator = view.makeIterator()

        #expect(view.total == nil)
        #expect(Collection.Permutations(distinct: Array(0..<30)).total == nil)
        #expect(iterator.next() == Array(0..<30))
    }

    @Test
    func `many equal elements keep the total small`() {
        let view = Collection.Permutations(distinct: [Int](repeating: 0, count: 100) + [1])

        #expect(view.total == 101)
    }
}
