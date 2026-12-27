import Collection
import Collection_Test_Support
import Testing

@Suite
struct `Collection.Strided Tests` {}

extension `Collection.Strided Tests` {
    @Test
    func `every third element starts with the first`() throws {
        let view = try #require(Collection.Strided(base: "abcdefgh", step: 3))

        #expect(String(view) == "adg")
    }

    @Test(arguments: 0...7, 1...9)
    func `the view equals the eager selection and moves both ways`(_ count: Int, _ step: Int) throws {
        let base = Array(0..<count)
        let expected = base.filter { $0 % step == 0 }
        let size = Cardinal(UInt(step))
        let random = try #require(Collection.Strided(base: base, step: size))
        let linear = try #require(Collection.Strided(base: base.lazy.filter { _ in true }, step: size))
        let forward = try #require(Collection.Strided(base: AnyCollection(base), step: size))

        #expect(Collection.Laws.traversal(random, expected, by: ==))
        #expect(Collection.Laws.traversal(linear, expected, by: ==))
        #expect(Array(forward) == expected)
    }

    @Test
    func `a step of zero gives no view`() {
        #expect(Collection.Strided(base: [1, 2], step: .zero) == nil)
    }

    @Test
    func `the largest base and step are moved over without walking`() throws {
        let view = try #require(Collection.Strided(base: 0..<Int.max, step: 2))
        let whole = try #require(Collection.Strided(base: 0..<Int.max, step: Cardinal(UInt.max)))

        #expect(view.count == 1 << 62)
        #expect(view.last == Int.max - 1)
        #expect(view.dropFirst(Int.max / 2).elementsEqual([Int.max - 1]))
        #expect(Array(whole) == [0])
    }
}

extension `Collection.Strided Tests` {
    @Test(arguments: Collection.Laws.Departure.allCases.filter { $0 != .element })
    func `a move outside the bounds stops`(_ departure: Collection.Laws.Departure) async {
        await #expect(processExitsWith: .failure) { [departure] in
            guard let view = Collection.Strided(base: Collection.Laws.Lenient(count: 6), step: 4) else { return }
            departure(view)
        }
    }
}
