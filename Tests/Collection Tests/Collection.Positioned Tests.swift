import Collection
import Testing

@Suite
struct `Collection.Positioned Tests` {}

private struct Counted: Swift::Collection {
    final class Steps {
        var count = 0
    }

    let steps = Steps()

    var startIndex: Int { 0 }
    var endIndex: Int { 100 }
    subscript(position: Int) -> Int { position }

    func index(after i: Int) -> Int {
        steps.count += 1
        return i + 1
    }
}

extension `Collection.Positioned Tests` {
    @Test
    func `a walk of the pairs steps once for each element`() {
        let base = Counted()
        let view = Collection.Pairs(base: base)
        var place = view.startIndex
        while place != view.endIndex {
            _ = view[place]
            place = view.index(after: place)
        }

        #expect(base.steps.count == 100)
    }

    @Test
    func `a walk of the pieces steps once for each element`() throws {
        let base = Counted()
        let view = try #require(Collection.Pieces(base: base, size: 4))
        var place = view.startIndex
        while place != view.endIndex {
            _ = view[place]
            place = view.index(after: place)
        }

        #expect(base.steps.count == 100)
    }

    @Test
    func `a move and a distance between late places walk only what lies between them`() throws {
        let base = Counted()
        let strided = try #require(Collection.Strided(base: base, step: 2))
        let windows = try #require(Collection.Windows(base: base, size: 2))
        let pairs = Collection.Pairs(base: base)

        let stride = strided.index(strided.startIndex, offsetBy: 40)
        let window = windows.index(windows.startIndex, offsetBy: 80)
        let pair = pairs.index(pairs.startIndex, offsetBy: 80)
        base.steps.count = 0

        let further = strided.index(stride, offsetBy: 1)
        #expect(strided.distance(from: stride, to: further) == 1)
        #expect(strided.index(stride, offsetBy: 0) == stride)
        #expect(strided.index(stride, offsetBy: 1, limitedBy: strided.endIndex) == further)
        #expect(windows.distance(from: window, to: windows.index(window, offsetBy: 1)) == 1)
        #expect(pairs.distance(from: pair, to: pairs.index(pair, offsetBy: 1)) == 1)
        #expect(base.steps.count <= 16)
    }

    @Test
    func `a limit at the place itself stops a move`() {
        let view = Collection.Pairs(base: [1, 2, 3, 4])
        let second = view.index(after: view.startIndex)

        #expect(view.index(second, offsetBy: 1, limitedBy: second) == nil)
    }
}
