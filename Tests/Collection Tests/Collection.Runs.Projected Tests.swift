import Collection
import Collection_Test_Support
import Testing

@Suite
struct `Collection.Runs.Projected Tests` {}

extension `Collection.Runs.Projected Tests` {
    @Test
    func `each run carries the value its elements share`() {
        let view = Collection.Runs.Projected(base: ["an", "at", "bee", "ox"], by: \.count)

        #expect(view.map(\.value) == [2, 3, 2])
        #expect(view.map { Array($0.run) } == [["an", "at"], ["bee"], ["ox"]])
    }

    @Test(arguments: [[], [1], [1, 3], [1, 2], [2, 4, 1, 3, 6], [1, 2, 3, 4]])
    func `the view equals the eager runs and moves both ways`(_ base: [Int]) {
        let expected = base.reduce(into: [(value: Int, run: [Int])]()) { runs, element in
            if let last = runs.indices.last, runs[last].value == element % 2 {
                runs[last].run.append(element)
            } else {
                runs.append((element % 2, [element]))
            }
        }
        let view = Collection.Runs.Projected(base: base) { $0 % 2 }

        #expect(Collection.Laws.traversal(view, expected) { $0.value == $1.value && Array($0.run) == $1.run })
        #expect(view.flatMap(\.run) == base)
    }
}

extension `Collection.Runs.Projected Tests` {
    final class Counter {
        var calls = 0
    }

    @Test
    func `each element is projected once, and the one that ends a run once more`() {
        let counter = Counter()
        let view = Collection.Runs.Projected(base: [1, 1, 1, 2, 2]) { element in
            counter.calls += 1
            return element
        }
        #expect(counter.calls == 4)

        _ = view.index(after: view.startIndex)
        #expect(counter.calls == 6)

        counter.calls = 0
        _ = view.index(before: view.endIndex)
        #expect(counter.calls == 3)
    }
}

extension `Collection.Runs.Projected Tests` {
    @Test(arguments: Collection.Laws.Departure.allCases)
    func `a use outside the bounds stops`(_ departure: Collection.Laws.Departure) async {
        await #expect(processExitsWith: .failure) { [departure] in
            let view = Collection.Runs.Projected(base: Collection.Laws.Lenient(count: 6)) { $0 / 4 }
            departure(view)
        }
    }
}
