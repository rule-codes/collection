#if Search && Repetition
    import Collection
    import Search
    import Repetition
    import Cardinal
    import Predicate
    import Testing

    @Suite
    struct `Repetition.Predicate Tests` {
        @Test
        func `selection returns a slice without mutating its source`() throws {
            let input = "abc--def"
            let selection = Repetition(
                (Cardinal(UInt(1))...),
                operation: Predicate<Character> { $0 != "-" }
            )
            #expect(try selection(input) == "abc")
            #expect(input == "abc--def")
        }

        @Test
        func `an unsatisfied selection throws its typed failure`() {
            let selection = Repetition(
                (Cardinal(UInt(1))...),
                operation: Predicate<Character> { $0 != "-" }
            )
            #expect(
                throws: Repetition<PartialRangeFrom<Cardinal>, Void>.Error.insufficient(actual: 0)
            ) { _ = try selection("--") }
        }

        @Test
        func `the end in a collection is the first element the predicate refuses`() throws {
            let whole = Collection.Slice.Bounded<Int>([9, 1, 2, 3, 4])
            let input = whole[whole.index(after: whole.startIndex)...]
            let small = Repetition((Cardinal(UInt(1))...), operation: Predicate<Int> { $0 < 3 })
            #expect(input[try small.end(inCollection: input)] == 3)
            let any = Repetition((Cardinal(UInt(1))...), operation: Predicate<Int> { _ in true })
            #expect(try any.end(inCollection: input) == input.endIndex)
        }
    }

#endif
