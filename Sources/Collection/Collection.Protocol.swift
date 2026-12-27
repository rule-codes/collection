public import Cardinal
public import Index
public import Ordinal
public import Property
public import Sequence
public import Tagged

extension Collection {

    public protocol `Protocol`: Sequence.Borrowing.`Protocol`, ~Copyable
    where
        Element: ~Copyable,
        Iterator.Element == Element,
        Iterator.Failure == Never
    {
        associatedtype Index: Swift::Comparable & ~Escapable =
            Index::Index<Element>

        var startIndex: Index { get }

        var endIndex: Index { get }

        subscript(_ position: Index) -> Element { get }

        var count: Index::Index<Element>.Count { borrowing get }

        func index(after i: Index) -> Index
    }
}

extension Collection.`Protocol` where Self: ~Copyable {

    @inlinable
    public var count: Index::Index<Element>.Count {
        borrowing get {
            var i = startIndex
            let end = endIndex
            var n = Cardinal.zero
            while i < end {
                n = n.add.saturating(.one)
                i = index(after: i)
            }
            return Index::Index<Element>.Count(_unchecked: n)
        }
    }
}

extension Collection.`Protocol` where Self: ~Copyable {

    @inlinable
    public var isEmpty: Bool { startIndex == endIndex }

    @inlinable
    // swift-linter:disable:next compound identifier
    // REASON: mirrors `Swift.Collection.formIndex(after:)`, the standard library name for advancing an index in place.
    public func formIndex(after i: inout Index) {
        i = index(after: i)
    }
}

extension Collection.`Protocol` where Self: ~Copyable {

    @inlinable
    public var max: Property::Property<Collection.Max, Self>.Inout {
        mutating _read {
            yield Property::Property<Collection.Max, Self>.Inout(&self)
        }
    }
}

extension Collection.`Protocol` where Self: ~Copyable {

    @inlinable
    public var min: Property::Property<Collection.Min, Self>.Inout {
        mutating _read {
            yield Property::Property<Collection.Min, Self>.Inout(&self)
        }
    }
}
