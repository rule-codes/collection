#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Collection
    import Testing

    extension Allocations {
        static let window = Window([3, 1, 5, 5, 2])

        @Test
        func `Collection count by hand`() {
            Self.record("Collection.`Protocol`.count", expected: 0) { Benchmark.consume(Self.window.count) }
        }

        @Test
        func `Collection first by hand`() {
            Self.record("Collection.`Protocol`.first", expected: 0) { Benchmark.consume(Self.window.first) }
        }

        @Test
        func `Collection formIndex by hand`() {
            Self.record("Collection.`Protocol`.formIndex(after:)", expected: 0) {
                var index = Self.window.startIndex
                Self.window.formIndex(after: &index)
                Benchmark.consume(index)
            }
        }

        @Test
        func `Collection isEmpty by hand`() {
            Self.record("Collection.`Protocol`.isEmpty", expected: 0) { Benchmark.consume(Self.window.isEmpty) }
        }

        @Test
        func `Collection max by hand`() {
            Self.record("Collection.`Protocol`.max", expected: 0) {
                var window = Self.window
                Benchmark.consume(window.max.index())
            }
        }

        @Test
        func `Collection min by hand`() {
            Self.record("Collection.`Protocol`.min", expected: 0) {
                var window = Self.window
                Benchmark.consume(window.min.index())
            }
        }

        @Test
        func `Property Inout extrema by hand`() {
            Self.record("Property::Property.Inout.index()", expected: 0) {
                var window = Self.window
                Benchmark.consume(window.max.index())
                Benchmark.consume(window.min.index())
            }
            Self.record("Property::Property.Inout.index(by: Order::Order.Comparator<Base.Element>)", expected: 0) {
                var window = Self.window
                Benchmark.consume(window.max.index(by: .descending))
                Benchmark.consume(window.min.index(by: .descending))
            }
            Self.record("Property::Property.Inout.callAsFunction()", expected: 0) {
                var window = Self.window
                Benchmark.consume(window.max())
                Benchmark.consume(window.min())
            }
            Self.record("Property::Property.Inout.callAsFunction(by: Order::Order.Comparator<Base.Element>)", expected: 0) {
                var window = Self.window
                Benchmark.consume(window.max(by: .descending))
                Benchmark.consume(window.min(by: .descending))
            }
        }

        @Test
        func `Collection Slice by hand`() {
            Self.record("Collection.Slice.`Protocol`.slice", expected: 0) {
                var window = Self.window
                Benchmark.consume(window.slice.base.value.count)
            }
            let middle = Self.window.index(after: Self.window.startIndex)
            Self.record("Collection.Slice.`Protocol`.subscript(_: PartialRangeFrom<Index>)", expected: 0) {
                Benchmark.consume(Self.window[middle...].count)
            }
            Self.record("Collection.Slice.`Protocol`.subscript(_: PartialRangeUpTo<Index>)", expected: 0) {
                Benchmark.consume(Self.window[..<middle].count)
            }
        }

        @Test
        func `Collection Remove by hand`() {
            Self.record("Collection.Remove.Last.remove", expected: 0) {
                var window = Self.window
                Benchmark.consume(window.remove.last())
            }
            Self.record("Collection.Remove.View.last()", expected: 0) {
                var window = Self.window
                Benchmark.consume(window.remove.last())
                Benchmark.consume(window.remove.last())
            }
            Self.record("Collection.Remove.View.init(_:)", expected: 0) {
                var window = Self.window
                let last = unsafe withUnsafeMutablePointer(to: &window) { base in
                    var view = unsafe Collection.Remove.View(base)
                    return view.last()
                }
                Benchmark.consume(last)
            }
        }

        @Test
        func `Collection Slice Bounded by hand`() {
            let bounded = Collection.Slice.Bounded([3, 1, 5, 5, 2])
            let second = bounded.index(after: bounded.startIndex)
            Self.record("Collection.Slice.Bounded.index(after:)", expected: 0) {
                Benchmark.consume(bounded.index(after: bounded.startIndex))
            }
            Self.record("Collection.Slice.Bounded.subscript(_: Index::Index<Element>)", expected: 0) {
                Benchmark.consume(bounded[second])
            }
            Self.record("Collection.Slice.Bounded.subscript(_: Range<Index::Index<Element>>)", expected: 0) {
                Benchmark.consume(bounded[second..<bounded.endIndex].startIndex)
            }
            Self.record("Collection.Slice.Bounded.makeIterator()", expected: 0) {
                _ = bounded.makeIterator()
            }
        }

        @Test
        func `Swift Collection extensions by hand`() {
            let numbers = Self.numbers
            let needle = [7, 3]
            let drop: Set<Int> = [1, 4]
            Self.record("Swift.Collection.firstIndex(of:)", expected: 0) {
                Benchmark.consume(numbers.firstIndex(of: needle))
            }
            Self.record("Swift.Collection.trimming(_:)", expected: 0) {
                Benchmark.consume(numbers.trimming(drop).count)
            }
            Self.record("Swift.Collection.trimming(where:)", expected: 0) {
                Benchmark.consume(numbers.trimming(where: { $0 < 2 }).count)
            }
        }
    }
#endif
