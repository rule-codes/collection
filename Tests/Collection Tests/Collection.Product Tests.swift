import Collection
import Testing

@Suite
struct `Collection.Product Tests` {}

extension `Collection.Product Tests` {
    @Test
    func `pairs are listed with the second moving fastest`() throws {
        let product = try #require(Collection.Product([1, 2], "ab"))

        #expect(product.map { "\($0.0)\($0.1)" } == ["1a", "1b", "2a", "2b"])
        #expect(product.count == 4)
    }

    @Test(arguments: [(0, 0), (0, 3), (3, 0), (1, 1), (3, 4)])
    func `indices move both ways and by any distance`(_ sizes: (Int, Int)) throws {
        let product = try #require(Collection.Product(0..<sizes.0, 0..<sizes.1))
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
    func `a count that does not fit gives no product`() {
        #expect(Collection.Product(0..<Int.max, 0..<2) == nil)
    }

    @Test
    func `the largest count is indexed without walking`() throws {
        let product = try #require(Collection.Product(0..<Int.max, 0..<1))
        let last = product.index(before: product.endIndex)

        #expect(product.count == Int.max)
        #expect(product[last] == (Int.max - 1, 0))
        #expect(product.distance(from: product.startIndex, to: product.endIndex) == Int.max)
    }

    @Test
    func `generic code moves over the largest product without walking`() throws {
        let product = try #require(Collection.Product(0..<Int.max, 0..<1))

        #expect(product.dropFirst(Int.max - 1).elementsEqual([(Int.max - 1, 0)], by: ==))
        #expect(product.suffix(1).count == 1)
    }

    @Test
    func `subscript at endIndex stops`() async {
        await #expect(processExitsWith: .failure) {
            guard let product = Collection.Product([1], [2]) else { return }
            _ = product[product.endIndex]
        }
    }
}
