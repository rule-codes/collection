#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Collection
    import Predicate
    import Repetition
    import Search
    import Testing

    extension Allocations {
        static let numbers = [1, 2, 7, 3, 4]
        static let pair = Cardinal(UInt(2))...Cardinal(UInt(2))

        @Test
        func `Cardinal Range selection by hand`() {
            Self.record("Cardinal.Range.end(inCollection:)", expected: 0) {
                do { Benchmark.consume(try Self.pair.end(inCollection: Self.window)) } catch {}
            }
            Self.record("Cardinal.Range.end(in:)", expected: 0) {
                do { Benchmark.consume(try Self.pair.end(in: Self.numbers)) } catch {}
            }
            Self.record("Cardinal.Range.callAsFunction(_:)", expected: 0) {
                do { Benchmark.consume(try Self.pair(Self.numbers)) } catch {}
            }
        }

        @Test
        func `Repetition selection by hand`() {
            let small = Repetition(Cardinal(UInt(1))..., operation: Predicate<Int> { $0 < 5 })
            Self.record("Repetition.end(inCollection:)", expected: 0) {
                do { Benchmark.consume(try small.end(inCollection: Self.window)) } catch {}
            }
            Self.record("Repetition.end(in:)", expected: 0) {
                do { Benchmark.consume(try small.end(in: Self.numbers)) } catch {}
            }
            Self.record("Repetition.callAsFunction(_:)", expected: 0) {
                do { Benchmark.consume(try small(Self.numbers)) } catch {}
            }
        }

        @Test
        func `Search Selection by hand`() {
            let before = Search([7, 3]).selecting(.start)
            Self.record("Search.Selection.end(inCollection:)", expected: 0) {
                do { Benchmark.consume(try before.end(inCollection: Window(Self.numbers))) } catch {}
            }
            Self.record("Search.Selection.end(in:)", expected: 0) {
                do { Benchmark.consume(try before.end(in: Self.numbers)) } catch {}
            }
            Self.record("Search.Selection.callAsFunction(_:)", expected: 0) {
                do { Benchmark.consume(try before(Self.numbers)) } catch {}
            }
        }

        @Test
        func `Collection Rotated by hand`() {
            let rotated = Collection.Rotated(base: Self.numbers, startOffset: .zero)
            let second = rotated.index(after: rotated.startIndex)
            Self.record("Collection.Rotated.startIndex", expected: 0) { Benchmark.consume(rotated.startIndex) }
            Self.record("Collection.Rotated.endIndex", expected: 0) { Benchmark.consume(rotated.endIndex) }
            Self.record("Collection.Rotated.index(after:)", expected: 0) {
                Benchmark.consume(rotated.index(after: second))
            }
            Self.record("Collection.Rotated.index(before:)", expected: 0) {
                Benchmark.consume(rotated.index(before: second))
            }
            Self.record("Collection.Rotated.index(_:offsetBy:)", expected: 0) {
                Benchmark.consume(rotated.index(second, offsetBy: 2))
            }
            Self.record("Collection.Rotated.distance(from:to:)", expected: 0) {
                Benchmark.consume(rotated.distance(from: rotated.startIndex, to: second))
            }
            Self.record("Collection.Rotated.subscript(_:)", expected: 0) { Benchmark.consume(rotated[second]) }
        }

        @Test
        func `Collection Combinations by hand`() {
            Self.record(
                "Collection.Combinations.init(base:size:)",
                expected: 1
            ) {
                Benchmark.consume(Collection.Combinations(base: Self.numbers, size: Cardinal(UInt(2))))
            }
            Self.record(
                "Collection.Combinations.init(base: Base, sizes: Swift::ClosedRange<Cardinal>)",
                expected: 1
            ) {
                Benchmark.consume(Collection.Combinations(base: Self.numbers, sizes: Cardinal(UInt(2))...Cardinal(UInt(2))))
            }
            Self.record(
                "Collection.Combinations.init(base: Base, sizes: Swift::Range<Cardinal>)",
                expected: 1
            ) {
                Benchmark.consume(Collection.Combinations(base: Self.numbers, sizes: Cardinal(UInt(2))..<Cardinal(UInt(3))))
            }
        }

        @Test
        func `Collection Permutations by hand`() {
            Self.record(
                "Collection.Permutations.init(base:)",
                expected: 1
            ) {
                Benchmark.consume(Collection.Permutations(base: Self.numbers))
            }
            Self.record(
                "Collection.Permutations.init(base:length:)",
                expected: 1
            ) {
                Benchmark.consume(Collection.Permutations(base: Self.numbers, length: Cardinal(UInt(2))))
            }
            Self.record(
                "Collection.Permutations.init(base: Base, lengths: Swift::ClosedRange<Cardinal>)",
                expected: 1
            ) {
                Benchmark.consume(Collection.Permutations(base: Self.numbers, lengths: Cardinal(UInt(2))...Cardinal(UInt(2))))
            }
            Self.record(
                "Collection.Permutations.init(base: Base, lengths: Swift::Range<Cardinal>)",
                expected: 1
            ) {
                Benchmark.consume(Collection.Permutations(base: Self.numbers, lengths: Cardinal(UInt(2))..<Cardinal(UInt(3))))
            }
            Self.record(
                "Collection.Permutations.init(distinct:)",
                expected: 2
            ) {
                Benchmark.consume(Collection.Permutations(distinct: Self.numbers))
            }
            Self.record(
                "Collection.Permutations.init(distinct:length:)",
                expected: 2
            ) {
                Benchmark.consume(Collection.Permutations(distinct: Self.numbers, length: Cardinal(UInt(2))))
            }
            Self.record(
                "Collection.Permutations.init(distinct: Base, lengths: Swift::ClosedRange<Cardinal>)",
                expected: 2
            ) {
                Benchmark.consume(Collection.Permutations(distinct: Self.numbers, lengths: Cardinal(UInt(2))...Cardinal(UInt(2))))
            }
            Self.record(
                "Collection.Permutations.init(distinct: Base, lengths: Swift::Range<Cardinal>)",
                expected: 2
            ) {
                Benchmark.consume(Collection.Permutations(distinct: Self.numbers, lengths: Cardinal(UInt(2))..<Cardinal(UInt(3))))
            }
            let permutations = Collection.Permutations(base: Self.numbers)
            Self.record(
                "Collection.Permutations.makeIterator()",
                expected: 1
            ) {
                Benchmark.consume(permutations.makeIterator())
            }
        }

        @Test
        func `Collection Split by hand`() {
            Self.record(
                "Collection.Split.init(base:separator:limit:omitting:)",
                expected: 1
            ) {
                Benchmark.consume(Collection.Split(base: Self.numbers, separator: 7))
            }
        }

        @Test
        func `Collection Pairs by hand`() {
            let pairs = Collection.Pairs(base: Self.numbers)
            let second = pairs.index(after: pairs.startIndex)
            Self.record("Collection.Pairs.subscript(_:)", expected: 0) { Benchmark.consume(pairs[second]) }
            Self.record("Collection.Pairs.index(_:offsetBy:)", expected: 0) {
                Benchmark.consume(pairs.index(second, offsetBy: 2))
            }
            Self.record("Collection.Pairs.index(before:)", expected: 0) {
                Benchmark.consume(pairs.index(before: second))
            }
        }

        @Test
        func `Collection Runs Projected by hand`() {
            let runs = Collection.Runs.Projected(base: Self.numbers, by: { $0 % 2 })
            Self.record("Collection.Runs.Projected.subscript(_:)", expected: 0) {
                Benchmark.consume(runs[runs.startIndex])
            }
        }

        enum Node {}

        @Test
        func `Tagged collection by hand`() {
            let nodes = Tagged<Node, Window>(_unchecked: Self.window)
            let first = nodes.startIndex
            Self.record("Tagged.count", expected: 0) { Benchmark.consume(nodes.count) }
            Self.record("Tagged.isEmpty", expected: 0) { Benchmark.consume(nodes.isEmpty) }
            Self.record("Tagged.startIndex", expected: 0) { Benchmark.consume(nodes.startIndex) }
            Self.record("Tagged.endIndex", expected: 0) { Benchmark.consume(nodes.endIndex) }
            Self.record("Tagged.index(after:)", expected: 0) { Benchmark.consume(nodes.index(after: first)) }
            Self.record("Tagged.subscript(_:)", expected: 0) { Benchmark.consume(nodes[first]) }
        }
    }
#endif
