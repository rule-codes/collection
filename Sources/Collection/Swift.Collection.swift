extension Swift.Collection {

    @inlinable
    public func trimming(where predicate: (Element) -> Bool) -> SubSequence {
        var start = startIndex
        while start != endIndex, predicate(self[start]) {
            start = index(after: start)
        }
        if start == endIndex {
            return self[start..<start]
        }
        var lastNonTrimIndex = start
        var i = start
        while i != endIndex {
            if !predicate(self[i]) {
                lastNonTrimIndex = i
            }
            i = index(after: i)
        }
        let end = index(after: lastNonTrimIndex)
        return self[start..<end]
    }
}
