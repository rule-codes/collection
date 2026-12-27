import Cardinal
import Collection
import Testing

private func binomial(_ available: Int, _ chosen: Int) -> Int {
    chosen == 0 ? 1 : available == 0 ? 0 : binomial(available - 1, chosen - 1) + binomial(available - 1, chosen)
}

@Suite
struct `Collection.Combinations Tests` {}

extension `Collection.Combinations Tests` {
    @Test
    func `combinations of a size are listed lexicographically`() {
        let view = Collection.Combinations(base: "abcd", size: 2)

        #expect(view.map { String($0) } == ["ab", "ac", "ad", "bc", "bd", "cd"])
    }

    @Test
    func `counts follow the binomial coefficient and each result is new`() {
        for available in 0...7 {
            for size in 0...8 {
                let view = Collection.Combinations(base: 0..<available, size: Cardinal(UInt(size)))
                let results = Array(view)

                #expect(results.count == binomial(available, size))
                #expect(view.total == Cardinal(UInt(binomial(available, size))))
                #expect(Set(results).count == results.count)
                #expect(results == results.sorted { $0.lexicographicallyPrecedes($1) })
                #expect(results.allSatisfy { $0.count == size && $0 == $0.sorted() })
            }
        }
    }

    @Test
    func `a range of sizes lists each size in turn`() {
        let view = Collection.Combinations(base: [1, 2, 3], sizes: 0...9)

        #expect(Array(view) == [[], [1], [2], [3], [1, 2], [1, 3], [2, 3], [1, 2, 3]])
        #expect(view.total == 8)
    }

    @Test
    func `a half open range excludes its upper size`() {
        let view = Collection.Combinations(base: [1, 2, 3], sizes: 1..<2)

        #expect(Array(view) == [[1], [2], [3]])
        #expect(Array(Collection.Combinations(base: [1, 2, 3], sizes: 2..<2)).isEmpty)
    }

    @Test
    func `an empty base has one combination of size zero`() {
        let none: [Int] = []

        #expect(Array(Collection.Combinations(base: none, size: 0)) == [[]])
        #expect(Array(Collection.Combinations(base: none, size: 1)).isEmpty)
    }

    @Test
    func `a size past every integer yields nothing`() {
        let view = Collection.Combinations(base: [1, 2], size: .max)

        #expect(Array(view).isEmpty)
        #expect(view.total == 0)
    }

    @Test
    func `a total that does not fit is absent and the view still iterates`() {
        let view = Collection.Combinations(base: 0..<100, size: 50)
        var iterator = view.makeIterator()

        #expect(view.total == nil)
        #expect(iterator.next() == Array(0..<50))
    }

    @Test
    func `the largest total below the limit is exact`() {
        let view = Collection.Combinations(base: 0..<67, size: 33)

        #expect(view.total == Cardinal(14_226_520_737_620_288_370))
    }
}

extension `Collection.Combinations Tests` {
    @Test
    func `the largest base has combinations of every size asked`() {
        #expect(Collection.Combinations(base: 0..<Int.max, sizes: 0..<2).total == 9_223_372_036_854_775_808)
        #expect(Collection.Combinations(base: 0..<Int.max, sizes: 0...1).total == 9_223_372_036_854_775_808)
        #expect(Collection.Combinations(base: 0..<Int.max, sizes: 0...Cardinal(UInt.max)).total == nil)
    }

    @Test
    func `a sum of totals that does not fit is absent`() {
        #expect(Collection.Combinations(base: 0..<65, sizes: 0...65).total == nil)
        #expect(Collection.Combinations(base: 0..<63, sizes: 0...63).total == 9_223_372_036_854_775_808)
    }

    @Test
    func `a total that is exactly one step too large is absent`() {
        #expect(Collection.Combinations(base: 0..<106, size: 17).total == nil)
    }
}
