import Collection
import Collection_Test_Support
import Testing

@Suite
struct `Collection.Split Tests` {}

extension `Collection.Split Tests` {
    @Test
    func `separators are left out and empty pieces are kept`() {
        let view = Collection.Split(base: ",a,,bc,", separator: ",")

        #expect(view.map { String($0) } == ["", "a", "", "bc", ""])
    }

    @Test(arguments: ["", ",", ",,", "a", "ab", "a,b", ",a", "a,", "ab,,c", ",ab,c,,"])
    func `the view equals the eager split and moves both ways`(_ text: String) {
        let expected = text.split(separator: ",", omittingEmptySubsequences: false).map { Array($0) }
        let linear = Collection.Split(base: text, separator: ",")
        let random = Collection.Split(base: Array(text)) { $0 == "," }
        let forward = Collection.Split(base: AnyCollection(text), separator: ",")

        #expect(Collection.Laws.traversal(linear, expected) { Array($0) == $1 })
        #expect(Collection.Laws.traversal(random, expected) { Array($0) == $1 })
        #expect(forward.map { Array($0) } == expected)
        #expect(String(linear.joined(separator: ",")) == text)
    }

    @Test(
        arguments: ["", ",", ",,", "a", "ab", "a,b", ",a", "a,", "ab,,c", ",ab,c,,", ",,a,,b,,c,,"],
        [Sequence.Omission.nothing, .empty]
    )
    func `a limit and an omission give the pieces split eagerly`(_ text: String, _ omission: Sequence.Omission) {
        let omits = omission == .empty
        for limit in 0...8 {
            let expected = text.split(separator: ",", maxSplits: limit, omittingEmptySubsequences: omits)
                .map { Array($0) }
            let number = Cardinal(UInt(limit))
            let linear = Collection.Split(base: text, separator: ",", limit: number, omitting: omission)
            let forward = Collection.Split(base: AnyCollection(text), limit: number, omitting: omission) {
                $0 == ","
            }

            #expect(Collection.Laws.traversal(linear, expected) { Array($0) == $1 })
            #expect(forward.map { Array($0) } == expected)
        }
        let expected = text.split(separator: ",", omittingEmptySubsequences: omits).map { Array($0) }
        let view = Collection.Split(base: text, separator: ",", omitting: omission)

        #expect(Collection.Laws.traversal(view, expected) { Array($0) == $1 })
    }

    @Test
    func `each index is a key`() {
        let view = Collection.Split(base: ",a,,b", separator: ",")

        #expect(Set(Array(view.indices) + view.indices + [view.endIndex]).count == 5)
    }
}

extension `Collection.Split Tests` {
    @Test(arguments: Collection.Laws.Departure.allCases)
    func `a use outside the bounds stops`(_ departure: Collection.Laws.Departure) async {
        await #expect(processExitsWith: .failure) { [departure] in
            let view = Collection.Split(base: Collection.Laws.Lenient(count: 6), separator: 0, omitting: .empty)
            departure(view)
        }
    }
}
