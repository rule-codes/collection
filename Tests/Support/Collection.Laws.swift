public import Collection

extension Collection {
    public enum Laws {}
}

extension Collection.Laws {
    public static func positions<Base: Collection.`Protocol` & ~Copyable>(_ base: borrowing Base) -> Bool
    where Base.Index: Swift::Escapable {
        walk(base) != nil
    }

    public static func reversal<Base: Collection.Bidirectional & ~Copyable>(_ base: borrowing Base) -> Bool
    where Base.Index: Swift::Escapable {
        guard let places = walk(base) else { return false }
        return zip(places, places.dropFirst()).allSatisfy { base.index(before: $1) == $0 }
    }

    public static func access<Base: Collection.Access.Random & ~Copyable>(_ base: borrowing Base) -> Bool
    where Base.Index: Swift::Escapable, Base.Element: Swift::Copyable & Swift::Equatable {
        guard let places = walk(base)?.dropLast() else { return false }
        var backward: [Base.Element] = []
        for place in places.reversed() { backward.append(base[place]) }
        return places.map { base[$0] } == backward.reversed()
    }

    public static func slicing<Base: Collection.Slice.`Protocol` & ~Copyable>(_ base: borrowing Base) -> Bool
    where Base.Element: Swift::Copyable & Swift::Equatable {
        guard let places = walk(base) else { return false }
        return places.indices.allSatisfy { lower in
            places[lower...].allSatisfy { upper in
                agrees(base[places[lower]..<upper], base, from: places[lower], to: upper)
            }
        }
    }

    private static func agrees<Base: Collection.Slice.`Protocol` & ~Copyable>(
        _ part: borrowing Base,
        _ base: borrowing Base,
        from lower: Base.Index,
        to upper: Base.Index
    ) -> Bool where Base.Element: Swift::Copyable & Swift::Equatable {
        guard part.startIndex == lower, part.endIndex == upper, let places = walk(part) else { return false }
        return places.dropLast().allSatisfy { part[$0] == base[$0] }
    }

    private static func walk<Base: Collection.`Protocol` & ~Copyable>(_ base: borrowing Base) -> [Base.Index]?
    where Base.Index: Swift::Escapable {
        var places = [base.startIndex]
        var place = base.startIndex
        while place < base.endIndex {
            let next = base.index(after: place)
            guard next > place else { return nil }
            places.append(next)
            place = next
        }
        guard place == base.endIndex else { return nil }
        var count = Cardinal.zero
        for _ in places.dropFirst() { count = count.add.saturating(.one) }
        return base.count == Index::Index<Base.Element>.Count(_unchecked: count) ? places : nil
    }
}

extension Collection.Laws {
    package static func traversal<View: Swift::BidirectionalCollection, Expected>(
        _ view: View,
        _ expected: [Expected],
        by same: (View.Element, Expected) -> Bool
    ) -> Bool {
        var forward = [view.startIndex]
        while let last = forward.last, last != view.endIndex, forward.count <= expected.count {
            forward.append(view.index(after: last))
        }
        var backward = [view.endIndex]
        while let first = backward.last, first != view.startIndex, backward.count <= expected.count {
            backward.append(view.index(before: first))
        }
        guard forward.last == view.endIndex, forward == backward.reversed() else { return false }
        return view.count == expected.count
            && view.elementsEqual(expected, by: same)
            && forward.dropLast().elementsEqual(expected, by: { same(view[$0], $1) })
            && moves(view, forward)
    }

    private static func moves<View: Swift::BidirectionalCollection>(_ view: View, _ places: [View.Index]) -> Bool {
        places.enumerated().allSatisfy { from, start in
            places.enumerated().allSatisfy { to, end in
                view.index(start, offsetBy: to - from) == end
                    && view.distance(from: start, to: end) == to - from
                    && (start < end) == (from < to)
                    && limits(view, places, from: from, to: to)
            }
        }
    }

    private static func limits<View: Swift::BidirectionalCollection>(
        _ view: View,
        _ places: [View.Index],
        from: Int,
        to: Int
    ) -> Bool {
        places.enumerated().allSatisfy { bound, limit in
            let distance = to - from
            let passes = distance > 0 ? bound >= from && bound < to : distance < 0 && bound <= from && bound > to
            return view.index(places[from], offsetBy: distance, limitedBy: limit) == (passes ? nil : places[to])
        }
    }
}
