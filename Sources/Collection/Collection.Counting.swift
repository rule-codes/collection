public import Cardinal

extension Collection {
    @usableFromInline
    enum Counting {}
}

extension Collection.Counting {
    @usableFromInline
    static func bounded(_ sizes: Swift::Range<Cardinal>, by available: Int) -> Swift::Range<Int> {
        let upper = Swift::min(Int(clamping: sizes.upperBound), available + 1)
        return Swift::min(Int(clamping: sizes.lowerBound), upper)..<upper
    }

    @usableFromInline
    static func bounded(_ sizes: Swift::ClosedRange<Cardinal>, by available: Int) -> Swift::Range<Int> {
        let upper = Swift::min(Int(clamping: sizes.upperBound), available) + 1
        return Swift::min(Int(clamping: sizes.lowerBound), upper)..<upper
    }

    @inlinable
    static func total(of sizes: Swift::Range<Int>, counted count: (Int) -> UInt?) -> Cardinal? {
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
    static func choices(of chosen: Int, from available: Int) -> UInt? {
        guard chosen <= available else { return .zero }
        let smaller = Swift::min(chosen, available - chosen)
        var result: UInt = 1
        for step in 0..<smaller {
            let product = result.multipliedFullWidth(by: UInt(available - step))
            let divisor = UInt(step + 1)
            guard product.high < divisor else { return nil }
            result = divisor.dividingFullWidth(product).quotient
        }
        return result
    }

    @usableFromInline
    static func arrangements(of length: Int, from available: Int) -> UInt? {
        guard length <= available else { return .zero }
        var result: UInt = 1
        for step in 0..<length {
            let product = result.multipliedReportingOverflow(by: UInt(available - step))
            guard !product.overflow else { return nil }
            result = product.partialValue
        }
        return result
    }

    @usableFromInline
    static func arrangements(of length: Int, groups: [Int]) -> UInt? {
        var sequences = [UInt](repeating: .zero, count: length + 1)
        sequences[0] = 1
        for group in groups {
            for size in sequences.indices.reversed() {
                for taken in sequences.indices.prefix(Swift::min(group, size) + 1).dropFirst() {
                    let shorter = sequences[size - taken]
                    guard shorter != .zero else { continue }
                    guard let places = choices(of: taken, from: size) else { return nil }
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
