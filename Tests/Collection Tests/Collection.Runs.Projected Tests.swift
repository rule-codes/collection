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
