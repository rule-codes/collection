import Collection
import Collection_Test_Support
import Testing

@Suite
struct `Collection.Pieces Tests` {}

extension `Collection.Pieces Tests` {
    @Test
    func `the last piece is shorter where the size does not divide the count`() throws {
        let view = try #require(Collection.Pieces(base: "abcdefgh", size: 3))

        #expect(view.map { String($0) } == ["abc", "def", "gh"])
    }

    @Test(arguments: 0...7, 1...9)
    func `the view equals the eager pieces and moves both ways`(_ count: Int, _ length: Int) throws {
        let base = Array(0..<count)
        let expected = stride(from: 0, to: count, by: length).map { Array(base[$0..<min($0 + length, count)]) }
        let size = Cardinal(UInt(length))
        let random = try #require(Collection.Pieces(base: base, size: size))
        let linear = try #require(Collection.Pieces(base: base.lazy.filter { _ in true }, size: size))
        let forward = try #require(Collection.Pieces(base: AnyCollection(base), size: size))

        #expect(Collection.Laws.traversal(random, expected) { Array($0) == $1 })
        #expect(Collection.Laws.traversal(linear, expected) { Array($0) == $1 })
        #expect(forward.map { Array($0) } == expected)
        #expect(Array(random.joined()) == base)
    }

    @Test
    func `a size of zero gives no view`() {
        #expect(Collection.Pieces(base: [1, 2], size: .zero) == nil)
    }

    @Test
    func `the largest base is cut without walking`() throws {
        let view = try #require(Collection.Pieces(base: 0..<Int.max, size: 2))

        #expect(view.count == 1 << 62)
        #expect(view.last == Int.max - 1..<Int.max)
    }
}

extension `Collection.Pieces Tests` {
    @Test(arguments: Collection.Laws.Departure.allCases)
    func `a use outside the bounds stops`(_ departure: Collection.Laws.Departure) async {
        await #expect(processExitsWith: .failure) { [departure] in
            guard let view = Collection.Pieces(base: Collection.Laws.Lenient(count: 6), size: 4) else { return }
            departure(view)
        }
    }

    @Test
    func `each index is a key`() throws {
        let view = try #require(Collection.Pieces(base: 0..<5, size: 2))

        #expect(Set(Array(view.indices) + view.indices + [view.endIndex]).count == 4)
    }
}
