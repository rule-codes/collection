import Collection
import Collection_Test_Support
import Testing

@Suite
struct `Collection.Windows Tests` {}

extension `Collection.Windows Tests` {
    @Test
    func `windows of three move by one element`() throws {
        let view = try #require(Collection.Windows(base: "abcde", size: 3))

        #expect(view.map { String($0) } == ["abc", "bcd", "cde"])
    }

    @Test(arguments: 0...7, 1...9)
    func `the view equals the eager windows and moves both ways`(_ count: Int, _ length: Int) throws {
        let base = Array(0..<count)
        let expected = base.filter { $0 + length <= count }.map { Array($0..<$0 + length) }
        let size = Cardinal(UInt(length))
        let random = try #require(Collection.Windows(base: base, size: size))
        let linear = try #require(Collection.Windows(base: base.lazy.filter { _ in true }, size: size))
        let forward = try #require(Collection.Windows(base: AnyCollection(base), size: size))

        #expect(Collection.Laws.traversal(random, expected) { Array($0) == $1 })
        #expect(Collection.Laws.traversal(linear, expected) { Array($0) == $1 })
        #expect(forward.map { Array($0) } == expected)
    }

    @Test
    func `a size of zero gives no view`() {
        #expect(Collection.Windows(base: [1, 2], size: .zero) == nil)
    }

    @Test
    func `the largest base is moved over without walking`() throws {
        let view = try #require(Collection.Windows(base: 0..<Int.max, size: 3))

        #expect(view.count == Int.max - 2)
        #expect(view.last == Int.max - 3..<Int.max)
        #expect(view.dropFirst(Int.max - 3).elementsEqual([Int.max - 3..<Int.max]))
    }
}

extension `Collection.Windows Tests` {
    @Test
    func `a place is made from its range and gives it back`() throws {
        let windows = try #require(Collection.Windows(base: [1, 2, 3], size: 2))
        let place = Collection.Place(1..<3)

        #expect(windows[place] == [2, 3])
        #expect(windows.index(after: windows.startIndex) == place)
        #expect(windows.startIndex.range == 0..<2)
        #expect(windows.endIndex == Collection.Place(nil))
        #expect(windows.endIndex.range == nil)
    }
}

extension `Collection.Windows Tests` {
    @Test(arguments: Collection.Laws.Departure.allCases)
    func `a use outside the bounds stops`(_ departure: Collection.Laws.Departure) async {
        await #expect(processExitsWith: .failure) { [departure] in
            guard let view = Collection.Windows(base: Collection.Laws.Lenient(count: 6), size: 4) else { return }
            departure(view)
        }
    }

    @Test
    func `a move back from the end of a view without windows stops`() async {
        await #expect(processExitsWith: .failure) {
            guard let view = Collection.Windows(base: Collection.Laws.Lenient(count: 2), size: 4) else { return }
            _ = view.index(view.endIndex, offsetBy: -1)
        }
    }
}
