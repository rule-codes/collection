extension Swift.Collection where Element: Equatable {

    @inlinable
    // swift-linter:disable:next compound identifier
    // REASON: mirrors Swift.Collection.firstIndex(of:), for a needle of several elements.
    public func firstIndex<C: Swift.Collection>(of needle: C) -> Index?
    where C.Element == Element {
        let spare = count - needle.count
        guard spare >= .zero else { return nil }
        let last = index(startIndex, offsetBy: spare)
        var start = startIndex
        while start <= last {
            var position = start
            var sought = needle.startIndex
            while sought != needle.endIndex, self[position] == needle[sought] {
                formIndex(after: &position)
                needle.formIndex(after: &sought)
            }
            if sought == needle.endIndex { return start }
            formIndex(after: &start)
        }
        return nil
    }
}
