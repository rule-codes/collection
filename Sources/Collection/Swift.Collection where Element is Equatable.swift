extension Swift.Collection where Element: Equatable {

    @inlinable
    // swift-linter:disable:next compound identifier
    // REASON: mirrors Swift.Collection.firstIndex(of:), for a needle of several elements.
    public func firstIndex<C: Swift.Collection>(of needle: C) -> Index?
    where C.Element == Element {
        guard !needle.isEmpty else { return startIndex }
        guard needle.count <= count else { return nil }
        var i = startIndex
        let searchEnd = index(endIndex, offsetBy: -needle.count + 1)
        while i < searchEnd {
            var matches = true
            var selfIndex = i
            var needleIndex = needle.startIndex
            while needleIndex != needle.endIndex {
                if self[selfIndex] != needle[needleIndex] {
                    matches = false
                    break
                }
                selfIndex = index(after: selfIndex)
                needleIndex = needle.index(after: needleIndex)
            }
            if matches {
                return i
            }
            i = index(after: i)
        }
        return nil
    }
}
