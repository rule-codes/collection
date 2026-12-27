import Collection
import Collection_Test_Support
import Testing

@Suite
struct `Collection.Shares Tests` {}

extension `Collection.Shares Tests` {
    @Test
    func `the first shares are one element larger where the count does not divide`() throws {
        let view = try #require(Collection.Shares(base: "abcdefgh", count: 3))

        #expect(view.map { String($0) } == ["abc", "def", "gh"])
    }

    @Test
    func `more shares than elements leave the last shares empty`() throws {
        let view = try #require(Collection.Shares(base: [1, 2], count: 4))

        #expect(view.map { Array($0) } == [[1], [2], [], []])
    }

    @Test(arguments: 0...7, 1...9)
    func `the view equals the eager shares and moves both ways`(_ count: Int, _ shares: Int) throws {
        let base = Array(0..<count)
        var rest = base[...]
        let expected = (0..<shares).map { share in
            let part = Array(rest.prefix((rest.count + shares - share - 1) / (shares - share)))
            rest = rest.dropFirst(part.count)
            return part
        }
        let number = Cardinal(UInt(shares))
        let random = try #require(Collection.Shares(base: base, count: number))
        let linear = try #require(Collection.Shares(base: base.lazy.filter { _ in true }, count: number))
        let forward = try #require(Collection.Shares(base: AnyCollection(base), count: number))

        #expect(Collection.Laws.traversal(random, expected) { Array($0) == $1 })
        #expect(Collection.Laws.traversal(linear, expected) { Array($0) == $1 })
        #expect(forward.map { Array($0) } == expected)
        #expect(Array(random.joined()) == base)
    }

    @Test
    func `a count of zero of a base with elements, or past the largest integer, gives no view`() {
        #expect(Collection.Shares(base: [1, 2], count: .zero) == nil)
        #expect(Collection.Shares(base: [1, 2], count: Cardinal(UInt.max)) == nil)
    }

    @Test
    func `the largest base is cut without walking`() throws {
        let view = try #require(Collection.Shares(base: 0..<Int.max, count: Cardinal(UInt(Int.max))))

        #expect(view.last == Int.max - 1..<Int.max)
        #expect(view.dropFirst(Int.max - 1).elementsEqual([Int.max - 1..<Int.max]))
    }

    @Test
    func `an empty base is cut into zero shares`() throws {
        let view = try #require(Collection.Shares(base: [Int](), count: .zero))

        #expect(Collection.Laws.traversal(view, [[Int]]()) { Array($0) == $1 })
    }

    @Test
    func `each index is a key, also of empty shares`() throws {
        let view = try #require(Collection.Shares(base: [1, 2], count: 4))

        #expect(Set(Array(view.indices) + view.indices).count == 4)
    }
}

extension `Collection.Shares Tests` {
    @Test(arguments: Collection.Laws.Departure.allCases)
    func `a use outside the bounds stops`(_ departure: Collection.Laws.Departure) async {
        await #expect(processExitsWith: .failure) { [departure] in
            guard let view = Collection.Shares(base: Collection.Laws.Lenient(count: 6), count: 4) else { return }
            departure(view)
        }
    }
}
