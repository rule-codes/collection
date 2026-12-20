extension Swift.Collection where Element: Hashable {

    @inlinable
    public func trimming(_ elements: Set<Element>) -> SubSequence {
        trimming(where: elements.contains)
    }
}
