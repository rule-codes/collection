#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Collection
    import Testing

    extension Allocations {
        static let two = Cardinal(UInt(2))

        @Test
        func `distinct permutations keep one twin array, made where Element is Equatable`() {
            let numbers = Self.numbers
            let two = Self.two
            let closed = two...two
            let open = two..<two
            Self.record("Collection.Permutations.init(distinct:)", expected: 1) {
                Benchmark.consume(Collection.Permutations(distinct: numbers))
            }
            Self.record("Collection.Permutations.init(distinct:length:)", expected: 1) {
                Benchmark.consume(Collection.Permutations(distinct: numbers, length: two))
            }
            Self.record(
                "Collection.Permutations.init(distinct: Base, lengths: Swift::ClosedRange<Cardinal>)",
                expected: 1
            ) {
                Benchmark.consume(Collection.Permutations(distinct: numbers, lengths: closed))
            }
            Self.record(
                "Collection.Permutations.init(distinct: Base, lengths: Swift::Range<Cardinal>)",
                expected: 1
            ) {
                Benchmark.consume(Collection.Permutations(distinct: numbers, lengths: open))
            }
        }

        @Test
        func `a further combination and a mapped permutation each make one array`() {
            var combinations = Collection.Combinations(base: Self.numbers, size: Self.two).makeIterator()
            var permutations = Collection.Permutations(base: Self.numbers, length: Self.two).makeIterator()
            _ = combinations.next()
            _ = permutations.next()
            Self.record("Collection.Combinations.Iterator.next() after the first", expected: 1) {
                Benchmark.consume(combinations.next())
            }
            Self.record("Collection.Permutations.Iterator.next(mapping:) after the first", expected: 1) {
                Benchmark.consume(permutations.next { $0 &+ 1 })
            }
        }

        @Test
        func `the first combination makes its slots and its result`() {
            let view = Collection.Combinations(base: Self.numbers, size: Self.two)
            Self.record("Collection.Combinations.Iterator.next()", expected: 2) {
                var iterator = view.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `the first permutation makes one array and the second its slots too`() {
            let plain = Collection.Permutations(base: Self.numbers, length: Self.two)
            let distinct = Collection.Permutations(distinct: Self.numbers, length: Self.two)
            Self.record("Collection.Permutations.Iterator.next()", expected: 1) {
                var iterator = plain.makeIterator()
                Benchmark.consume(iterator.next())
            }
            Self.record("Collection.Permutations.Iterator.next() of distinct", expected: 1) {
                var iterator = distinct.makeIterator()
                Benchmark.consume(iterator.next())
            }
            Self.record("Collection.Permutations.Iterator.next() twice of distinct", expected: 3) {
                var iterator = distinct.makeIterator()
                Benchmark.consume(iterator.next())
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Collection Pieces Index by hand`() throws {
            let pieces = try #require(Collection.Pieces(base: Self.numbers, size: Self.two))
            let start = pieces.startIndex
            let second = pieces.index(after: start)
            Self.record("Collection.Pieces.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("Collection.Pieces.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("Collection.Pieces.Index.hash(into:)", expected: 0) {
                Benchmark.consume(second.hashValue)
            }
        }

        @Test
        func `a split on a separator keeps one predicate that closes over it`() {
            let numbers = Self.numbers
            Self.record("Collection.Split.init(base:separator:limit:omitting:)", expected: 1) {
                Benchmark.consume(Collection.Split(base: numbers, separator: 7))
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
        func `Collection Pieces by hand`() throws {
            let pieces = try #require(Collection.Pieces(base: Self.numbers, size: Self.two))
            let start = pieces.startIndex
            let second = pieces.index(after: start)
            let end = pieces.endIndex
            Self.record("Collection.Pieces.startIndex", expected: 0) { Benchmark.consume(pieces.startIndex) }
            Self.record("Collection.Pieces.endIndex", expected: 0) { Benchmark.consume(pieces.endIndex) }
            Self.record("Collection.Pieces.subscript(_:)", expected: 0) { Benchmark.consume(pieces[second]) }
            Self.record("Collection.Pieces.index(after:)", expected: 0) {
                Benchmark.consume(pieces.index(after: second))
            }
            Self.record("Collection.Pieces.index(before:)", expected: 0) {
                Benchmark.consume(pieces.index(before: second))
            }
            Self.record("Collection.Pieces.index(_:offsetBy:)", expected: 0) {
                Benchmark.consume(pieces.index(start, offsetBy: 2))
            }
            Self.record("Collection.Pieces.index(_:offsetBy:limitedBy:)", expected: 0) {
                Benchmark.consume(pieces.index(start, offsetBy: 2, limitedBy: end))
            }
            Self.record("Collection.Pieces.distance(from:to:)", expected: 0) {
                Benchmark.consume(pieces.distance(from: start, to: end))
            }
        }

        @Test
        func `Collection Product by hand`() {
            let product = Collection.Product(Self.numbers, Self.numbers)
            let start = product.startIndex
            let second = product.index(after: start)
            let end = product.endIndex
            Self.record("Collection.Product.subscript(_:)", expected: 0) { Benchmark.consume(product[second]) }
            Self.record("Collection.Product.index(after:)", expected: 0) {
                Benchmark.consume(product.index(after: second))
            }
            Self.record("Collection.Product.index(before:)", expected: 0) {
                Benchmark.consume(product.index(before: second))
            }
            Self.record("Collection.Product.index(_:offsetBy:)", expected: 0) {
                Benchmark.consume(product.index(start, offsetBy: 7))
            }
            Self.record("Collection.Product.index(_:offsetBy:limitedBy:)", expected: 0) {
                Benchmark.consume(product.index(start, offsetBy: 7, limitedBy: end))
            }
            Self.record("Collection.Product.distance(from:to:)", expected: 0) {
                Benchmark.consume(product.distance(from: start, to: end))
            }
        }

        @Test
        func `Collection Runs Projected by hand`() {
            let runs = Collection.Runs.Projected(base: Self.numbers, by: { $0 % 2 })
            let start = runs.startIndex
            Self.record("Collection.Runs.Projected.subscript(_:)", expected: 0) { Benchmark.consume(runs[start]) }
        }

        @Test
        func `Collection Shares by hand`() throws {
            let shares = try #require(Collection.Shares(base: Self.numbers, count: Self.two))
            let start = shares.startIndex
            let second = shares.index(after: start)
            let end = shares.endIndex
            Self.record("Collection.Shares.Index.==(_:_:)", expected: 0) { Benchmark.consume(start == second) }
            Self.record("Collection.Shares.Index.<(_:_:)", expected: 0) { Benchmark.consume(start < second) }
            Self.record("Collection.Shares.Index.hash(into:)", expected: 0) {
                var hasher = Hasher()
                second.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("Collection.Shares.startIndex", expected: 0) { Benchmark.consume(shares.startIndex) }
            Self.record("Collection.Shares.endIndex", expected: 0) { Benchmark.consume(shares.endIndex) }
            Self.record("Collection.Shares.subscript(_:)", expected: 0) { Benchmark.consume(shares[second]) }
            Self.record("Collection.Shares.index(after:)", expected: 0) {
                Benchmark.consume(shares.index(after: start))
            }
            Self.record("Collection.Shares.index(before:)", expected: 0) {
                Benchmark.consume(shares.index(before: second))
            }
            Self.record("Collection.Shares.index(_:offsetBy:)", expected: 0) {
                Benchmark.consume(shares.index(start, offsetBy: 1))
            }
            Self.record("Collection.Shares.index(_:offsetBy:limitedBy:)", expected: 0) {
                Benchmark.consume(shares.index(start, offsetBy: 1, limitedBy: end))
            }
            Self.record("Collection.Shares.distance(from:to:)", expected: 0) {
                Benchmark.consume(shares.distance(from: start, to: end))
            }
        }

        @Test
        func `Collection Split by hand`() {
            let split = Collection.Split(base: Self.numbers, where: { $0 == 7 })
            let start = split.startIndex
            let second = split.index(after: start)
            Self.record("Collection.Split.subscript(_:)", expected: 0) { Benchmark.consume(split[second]) }
            Self.record("Collection.Split.index(after:)", expected: 0) {
                Benchmark.consume(split.index(after: start))
            }
            Self.record("Collection.Split.index(before:)", expected: 0) {
                Benchmark.consume(split.index(before: second))
            }
        }

        @Test
        func `Collection Strided by hand`() throws {
            let strided = try #require(Collection.Strided(base: Self.numbers, step: Self.two))
            let start = strided.startIndex
            let second = strided.index(after: start)
            let end = strided.endIndex
            Self.record("Collection.Strided.startIndex", expected: 0) { Benchmark.consume(strided.startIndex) }
            Self.record("Collection.Strided.endIndex", expected: 0) { Benchmark.consume(strided.endIndex) }
            Self.record("Collection.Strided.subscript(_:)", expected: 0) { Benchmark.consume(strided[second]) }
            Self.record("Collection.Strided.index(after:)", expected: 0) {
                Benchmark.consume(strided.index(after: second))
            }
            Self.record("Collection.Strided.index(before:)", expected: 0) {
                Benchmark.consume(strided.index(before: second))
            }
            Self.record("Collection.Strided.index(_:offsetBy:)", expected: 0) {
                Benchmark.consume(strided.index(start, offsetBy: 2))
            }
            Self.record("Collection.Strided.index(_:offsetBy:limitedBy:)", expected: 0) {
                Benchmark.consume(strided.index(start, offsetBy: 2, limitedBy: end))
            }
            Self.record("Collection.Strided.distance(from:to:)", expected: 0) {
                Benchmark.consume(strided.distance(from: start, to: end))
            }
        }

        @Test
        func `Collection Windows by hand`() throws {
            let windows = try #require(Collection.Windows(base: Self.numbers, size: Self.two))
            let start = windows.startIndex
            let second = windows.index(after: start)
            let end = windows.endIndex
            Self.record("Collection.Windows.endIndex", expected: 0) { Benchmark.consume(windows.endIndex) }
            Self.record("Collection.Windows.subscript(_:)", expected: 0) { Benchmark.consume(windows[second]) }
            Self.record("Collection.Windows.index(after:)", expected: 0) {
                Benchmark.consume(windows.index(after: second))
            }
            Self.record("Collection.Windows.index(before:)", expected: 0) {
                Benchmark.consume(windows.index(before: second))
            }
            Self.record("Collection.Windows.index(_:offsetBy:)", expected: 0) {
                Benchmark.consume(windows.index(start, offsetBy: 2))
            }
            Self.record("Collection.Windows.index(_:offsetBy:limitedBy:)", expected: 0) {
                Benchmark.consume(windows.index(start, offsetBy: 2, limitedBy: end))
            }
            Self.record("Collection.Windows.distance(from:to:)", expected: 0) {
                Benchmark.consume(windows.distance(from: start, to: end))
            }
        }
    }
#endif
