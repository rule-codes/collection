import Collection
import Collection_Test_Support
import Testing

@Suite
struct `Collection.Runs Tests` {}

extension `Collection.Runs Tests` {
    @Test
    func `a run goes on while each neighbour rises`() {
        let view = Collection.Runs(base: [1, 3, 5, 2, 4, 4], where: <)

        #expect(view.map { Array($0) } == [[1, 3, 5], [2, 4], [4]])
    }

    @Test(arguments: [[], [1], [1, 1], [1, 2], [2, 1], [1, 2, 3], [3, 2, 1], [1, 2, 2, 5, 0, 0, 7]])
    func `the view equals the eager runs and moves both ways`(_ base: [Int]) {
        let expected = base.reduce(into: [[Int]]()) { runs, element in
            if let run = runs.indices.last, let last = runs[run].last, last < element {
                runs[run].append(element)
            } else {
                runs.append([element])
            }
        }
        let random = Collection.Runs(base: base, where: <)
        let linear = Collection.Runs(base: base.lazy.filter { _ in true }, where: <)
        let forward = Collection.Runs(base: AnyCollection(base), where: <)

        #expect(Collection.Laws.traversal(random, expected) { Array($0) == $1 })
        #expect(Collection.Laws.traversal(linear, expected) { Array($0) == $1 })
        #expect(forward.map { Array($0) } == expected)
        #expect(Array(random.joined()) == base)
    }

    @Test
    func `each index is a key`() {
        let view = Collection.Runs(base: [1, 3, 2, 1], where: <)

        #expect(Set(Array(view.indices) + view.indices + [view.endIndex]).count == 4)
    }
}

extension `Collection.Runs Tests` {
    @Test(arguments: Collection.Laws.Departure.allCases)
    func `a use outside the bounds stops`(_ departure: Collection.Laws.Departure) async {
        await #expect(processExitsWith: .failure) { [departure] in
            let view = Collection.Runs(base: Collection.Laws.Lenient(count: 6)) { $1 % 4 != 0 }
            departure(view)
        }
    }
}
