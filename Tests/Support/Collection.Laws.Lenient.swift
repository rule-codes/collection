import Collection

extension Collection.Laws {
    package struct Lenient: Sendable {
        package let count: Int

        package init(count: Int) {
            self.count = count
        }
    }
}

extension Collection.Laws.Lenient: Swift::RandomAccessCollection {
    package var startIndex: Int { .zero }

    package var endIndex: Int { count }

    package subscript(position: Int) -> Int { position }

    package subscript(bounds: Range<Int>) -> Slice<Self> { Slice(base: self, bounds: bounds) }

    package func index(after i: Int) -> Int { i + 1 }

    package func index(before i: Int) -> Int { i - 1 }

    package func index(_ i: Int, offsetBy distance: Int) -> Int { i + distance }

    package func distance(from start: Int, to end: Int) -> Int { end - start }
}
