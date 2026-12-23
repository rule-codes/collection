public import Collection

extension Collection {
    public enum Laws {}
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
