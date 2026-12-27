public import Cardinal

extension Collection {
    @usableFromInline
    enum Counting {}
}

extension Collection.Counting {
    @usableFromInline
    static func bounded(_ sizes: Swift::Range<Cardinal>, by available: Int) -> Swift::Range<UInt> {
        bounded(from: sizes.lowerBound, below: Swift::min(UInt(sizes.upperBound), available.magnitude + 1))
    }

    @usableFromInline
    static func bounded(_ sizes: Swift::ClosedRange<Cardinal>, by available: Int) -> Swift::Range<UInt> {
        bounded(from: sizes.lowerBound, below: Swift::min(UInt(sizes.upperBound), available.magnitude) + 1)
    }

    private static func bounded(from lower: Cardinal, below upper: UInt) -> Swift::Range<UInt> {
        Swift::min(UInt(lower), upper)..<upper
    }

    @inlinable
    static func total(of sizes: Swift::Range<UInt>, counted count: (UInt) -> UInt?) -> Cardinal? {
        var sum: UInt = .zero
        for size in sizes {
            guard let results = count(size) else { return nil }
            let next = sum.addingReportingOverflow(results)
            guard !next.overflow else { return nil }
            sum = next.partialValue
        }
        return Cardinal(sum)
    }

    @usableFromInline
    static func choices(of chosen: UInt, from available: UInt) -> UInt? {
        let smaller = Swift::min(chosen, available - chosen)
        var result: UInt = 1
        for step in 0..<smaller {
            let product = result.multipliedFullWidth(by: available - step)
            let divisor = step + 1
            guard product.high < divisor else { return nil }
            result = divisor.dividingFullWidth(product).quotient
        }
        return result
    }

    @usableFromInline
    static func arrangements(of length: UInt, from available: UInt) -> UInt? {
        var result: UInt = 1
        for step in 0..<length {
            let product = result.multipliedReportingOverflow(by: available - step)
            guard !product.overflow else { return nil }
            result = product.partialValue
        }
        return result
    }

    @usableFromInline
    static func arrangements(of length: UInt, groups: [Int]) -> UInt? {
        let length = Int(clamping: length)
        var sequences = [UInt](repeating: .zero, count: length + 1)
        sequences[0] = 1
        for group in groups {
            for size in sequences.indices.reversed() {
                for taken in sequences.indices.prefix(Swift::min(group, size) + 1).dropFirst() {
                    let shorter = sequences[size - taken]
                    guard shorter != .zero else { continue }
                    guard let places = choices(of: taken.magnitude, from: size.magnitude) else { return nil }
                    let product = shorter.multipliedReportingOverflow(by: places)
                    let sum = sequences[size].addingReportingOverflow(product.partialValue)
                    guard !product.overflow, !sum.overflow else { return nil }
                    sequences[size] = sum.partialValue
                }
            }
        }
        return sequences[length]
    }
}
