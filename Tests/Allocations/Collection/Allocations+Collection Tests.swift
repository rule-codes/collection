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
        func `Property Inout max by hand`() {
            Self.record(
                "Property::Property.Inout.index(by: Order::Order.Comparator<Base.Element>) where Base.Index: Escapable, Base: Collection.`Protocol`, Tag == Collection.Max",
                expected: 0
            ) {
                var window = Self.window
                Benchmark.consume(window.max.index(by: .descending))
            }
            Self.record(
                "Property::Property.Inout.index() where Base.Element: Comparable & SendableMetatype, Base.Index: Escapable, Base: Collection.`Protocol`, Tag == Collection.Max",
                expected: 0
            ) {
                var window = Self.window
                Benchmark.consume(window.max.index())
            }
            Self.record(
                "Property::Property.Inout.callAsFunction(by: Order::Order.Comparator<Base.Element>) where Base.Element: Copyable, Base.Index: Escapable, Base: Collection.`Protocol`, Tag == Collection.Max",
                expected: 0
            ) {
                var window = Self.window
                Benchmark.consume(window.max(by: .descending))
            }
            Self.record(
                "Property::Property.Inout.callAsFunction() where Base.Element: Copyable & Comparable & SendableMetatype, Base.Index: Escapable, Base: Collection.`Protocol`, Tag == Collection.Max",
                expected: 0
            ) {
                var window = Self.window
                Benchmark.consume(window.max())
            }
        }

        @Test
        func `Property Inout min by hand`() {
            Self.record(
                "Property::Property.Inout.index(by: Order::Order.Comparator<Base.Element>) where Base.Index: Escapable, Base: Collection.`Protocol`, Tag == Collection.Min",
                expected: 0
            ) {
                var window = Self.window
                Benchmark.consume(window.min.index(by: .descending))
            }
            Self.record(
                "Property::Property.Inout.index() where Base.Element: Comparable & SendableMetatype, Base.Index: Escapable, Base: Collection.`Protocol`, Tag == Collection.Min",
                expected: 0
            ) {
                var window = Self.window
                Benchmark.consume(window.min.index())
            }
            Self.record(
                "Property::Property.Inout.callAsFunction(by: Order::Order.Comparator<Base.Element>) where Base.Element: Copyable, Base.Index: Escapable, Base: Collection.`Protocol`, Tag == Collection.Min",
                expected: 0
            ) {
                var window = Self.window
                Benchmark.consume(window.min(by: .descending))
            }
            Self.record(
                "Property::Property.Inout.callAsFunction() where Base.Element: Copyable & Comparable & SendableMetatype, Base.Index: Escapable, Base: Collection.`Protocol`, Tag == Collection.Min",
                expected: 0
            ) {
                var window = Self.window
                Benchmark.consume(window.min())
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
            Self.record("Collection.Slice.Bounded.==(_:_:)", expected: 0) {
                Benchmark.consume(bounded == bounded)
            }
            Self.record("Collection.Slice.Bounded.hash(into:)", expected: 0) {
                var hasher = Hasher()
                bounded.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("Collection.Slice.Bounded.makeIterator()", expected: 0) {
                _ = bounded.makeIterator()
            }
        }

        @Test
        func `Swift Collection extensions by hand`() {
            let numbers = Self.numbers
            let needle = [7, 3]
            Self.record("Swift.Collection.firstIndex(of:)", expected: 0) {
                Benchmark.consume(numbers.firstIndex(of: needle))
            }
        }
    }
#endif
