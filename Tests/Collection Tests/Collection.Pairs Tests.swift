import Collection
import Collection_Test_Support
import Testing

@Suite
struct `Collection.Pairs Tests` {}

extension `Collection.Pairs Tests` {
    @Test
    func `each element is paired with the next`() {
        let view = Collection.Pairs(base: "abcd")

        #expect(view.map { "\($0.0)\($0.1)" } == ["ab", "bc", "cd"])
    }

    @Test(arguments: 0...7)
    func `the view equals the eager pairs and moves both ways`(_ count: Int) {
        let base = Array(0..<count)
        let expected = Array(zip(base, base.dropFirst()))
        let random = Collection.Pairs(base: base)
        let linear = Collection.Pairs(base: base.lazy.filter { _ in true })

        #expect(Collection.Laws.traversal(random, expected, by: ==))
        #expect(Collection.Laws.traversal(linear, expected, by: ==))
        #expect(Collection.Pairs(base: AnyCollection(base)).elementsEqual(expected, by: ==))
    }

    @Test
    func `a sequence that is walked once gives its pairs`() {
        var next = 0
        let once = AnyIterator {
            next += 1
            return next < 5 ? next : nil
        }

        #expect(Collection.Pairs(base: once).map { [$0.0, $0.1] } == [[1, 2], [2, 3], [3, 4]])
    }

    @Test
    func `the largest base is moved over without walking`() throws {
        let view = Collection.Pairs(base: 0..<Int.max)

        #expect(view.count == Int.max - 1)
        #expect(try #require(view.last) == (Int.max - 2, Int.max - 1))
    }
}

extension `Collection.Pairs Tests` {
    @Test(arguments: Collection.Laws.Departure.allCases)
    func `a use outside the bounds stops`(_ departure: Collection.Laws.Departure) async {
        await #expect(processExitsWith: .failure) { [departure] in
            let view = Collection.Pairs(base: Collection.Laws.Lenient(count: 6))
            departure(view)
        }
    }
}
