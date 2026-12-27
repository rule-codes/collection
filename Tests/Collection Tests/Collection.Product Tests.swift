import Collection
import Collection_Test_Support
import Testing

@Suite
struct `Collection.Product Tests` {}

extension `Collection.Product Tests` {
    @Test
    func `pairs are listed with the second moving fastest`() throws {
        let product = Collection.Product([1, 2], "ab")

        #expect(product.map { "\($0.0)\($0.1)" } == ["1a", "1b", "2a", "2b"])
        #expect(product.count == 4)
    }

    @Test(arguments: [(0, 0), (0, 3), (3, 0), (1, 1), (3, 4)])
    func `indices move both ways and by any distance`(_ sizes: (Int, Int)) throws {
        let product = Collection.Product(0..<sizes.0, 0..<sizes.1)
        let indices = Array(product.indices) + [product.endIndex]

        #expect(product.count == sizes.0 * sizes.1)
        #expect(indices.count == product.count + 1)
        var backwards = [product.endIndex]
        while backwards[0] != product.startIndex {
            backwards.insert(product.index(before: backwards[0]), at: 0)
        }
        #expect(backwards == indices)
        for (from, start) in indices.enumerated() {
            for (to, end) in indices.enumerated() {
                #expect(product.index(start, offsetBy: to - from) == end)
                #expect(product.distance(from: start, to: end) == to - from)
                #expect((start < end) == (from < to))
            }
        }
        #expect(product.reversed().count == product.count)
    }

    @Test
    func `the largest count is indexed without walking`() throws {
        let product = Collection.Product(0..<Int.max, 0..<1)
        let last = product.index(before: product.endIndex)

        #expect(product.count == Int.max)
        #expect(product[last] == (Int.max - 1, 0))
        #expect(product.distance(from: product.startIndex, to: product.endIndex) == Int.max)
    }

    @Test
    func `generic code moves over the largest product without walking`() throws {
        let product = Collection.Product(0..<Int.max, 0..<1)

        #expect(product.dropFirst(Int.max - 1).elementsEqual([(Int.max - 1, 0)], by: ==))
        #expect(product.suffix(1).count == 1)
    }

    @Test
    func `an endless first factor is read only as far as the results asked`() {
        var read = 0
        let endless = AnyIterator<Int> {
            read += 1
            return read
        }
        let product = Collection.Product(endless, "ab")

        #expect(read == 0)
        #expect(product.prefix(5).map { "\($0.0)\($0.1)" } == ["1a", "1b", "2a", "2b", "3a"])
        #expect(read == 3)
    }

    @Test
    func `an empty second factor ends the product of an endless first`() {
        #expect(Array(Collection.Product(sequence(first: 0) { $0 + 1 }, [Int]())).isEmpty)
    }

    @Test(arguments: [(0, 0), (0, 3), (3, 0), (1, 1), (3, 4)])
    func `a first factor walked once gives the pairs built eagerly`(_ sizes: (Int, Int)) {
        var expected: [[Int]] = []
        for first in 0..<sizes.0 {
            for second in 0..<sizes.1 { expected.append([first, second]) }
        }
        var rest = (0..<sizes.0).makeIterator()
        let once = Collection.Product(AnyIterator { rest.next() }, 0..<sizes.1)

        #expect(once.map { [$0.0, $0.1] } == expected)
        #expect(
            Collection.Laws.traversal(Collection.Product(0..<sizes.0, 0..<sizes.1), expected) {
                [$0.0, $0.1] == $1
            }
        )
    }

    @Test
    func `a product past the largest count is moved over in both directions`() {
        let product = Collection.Product(0..<Int.max, 0..<Int.max)
        let start = product.startIndex
        let far = product.index(start, offsetBy: Int.max)

        #expect(product[far] == (1, 0))
        #expect(product[product.index(far, offsetBy: Int.max - 1)] == (1, Int.max - 1))
        #expect(product.distance(from: start, to: far) == Int.max)
        #expect(product.distance(from: far, to: start) == -Int.max)
        #expect(product.index(far, offsetBy: -Int.max) == start)
        #expect(product.index(start, offsetBy: Int.max, limitedBy: product.index(before: far)) == nil)
        #expect(product[product.index(before: product.endIndex)] == (Int.max - 1, Int.max - 1))
    }

    @Test
    func `a move past either end stops at the limit`() {
        let product = Collection.Product([1, 2], [3, 4, 5])

        #expect(product.index(product.startIndex, offsetBy: 7, limitedBy: product.endIndex) == nil)
        #expect(product.index(product.endIndex, offsetBy: -7, limitedBy: product.startIndex) == nil)
        #expect(product.index(product.startIndex, offsetBy: 6, limitedBy: product.endIndex) == product.endIndex)
    }

    @Test
    func `each index is a key`() {
        let product = Collection.Product("ab", 0..<3)

        #expect(Set(Array(product.indices) + product.indices).count == 6)
    }

    @Test
    func `a move past the end stops`() async {
        await #expect(processExitsWith: .failure) {
            let product = Collection.Product([1, 2], [3, 4])
            _ = product.index(product.startIndex, offsetBy: 5)
        }
    }

    @Test
    func `a count that does not fit stops`() async {
        await #expect(processExitsWith: .failure) {
            print(Collection.Product(0..<Int.max, 0..<2).count)
        }
    }
}

extension `Collection.Product Tests` {
    @Test
    func `an index is made from the indices of both factors`() {
        let letters = "ab"
        let product = Collection.Product([1, 2], letters)
        let index = Collection.Product<[Int], String>.Index(
            first: 1,
            second: letters.index(after: letters.startIndex)
        )

        #expect(product[index] == (2, "b"))
        #expect(product.index(after: index) == product.endIndex)
        #expect(product.endIndex.first == 2)
        #expect(product.endIndex.second == letters.startIndex)
    }
}

extension `Collection.Product Tests` {
    @Test(arguments: Collection.Laws.Departure.allCases)
    func `a use outside the bounds stops`(_ departure: Collection.Laws.Departure) async {
        await #expect(processExitsWith: .failure) { [departure] in
            let view = Collection.Product(Collection.Laws.Lenient(count: 6), Collection.Laws.Lenient(count: 6))
            departure(view)
        }
    }

    @Test
    func `a move back into a row as wide as an integer counts does not overflow`() {
        let product = Collection.Product(0..<3, 0..<Int.max)

        #expect(product.index(.init(first: 1, second: 5), offsetBy: -10) == .init(first: 0, second: Int.max - 5))
        #expect(product.index(.init(first: 0, second: Int.max - 5), offsetBy: 10) == .init(first: 1, second: 5))
    }

    @Test
    func `an empty second factor leaves no place to move to`() {
        let product = Collection.Product([1, 2], [Int]())

        #expect(product.index(product.startIndex, offsetBy: 1, limitedBy: product.endIndex) == nil)
    }

    @Test
    func `a distance that fits is given where the whole rows between do not fit`() {
        let even = Collection.Product(0..<3, 0..<1 << 62)
        let odd = Collection.Product(0..<3, 0..<(1 << 62) + 1)

        #expect(even.distance(from: .init(first: 0, second: 1), to: .init(first: 2, second: 0)) == Int.max)
        #expect(odd.distance(from: .init(first: 2, second: 0), to: .init(first: 0, second: 3)) == -Int.max)
    }
}
