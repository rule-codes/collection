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
