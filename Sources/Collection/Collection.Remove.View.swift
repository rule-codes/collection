public import Sequence

extension Collection.Remove {

    @safe
    public struct View<Base: Collection.Remove.Last & ~Copyable>: ~Copyable, ~Escapable {
        @usableFromInline
        internal let _base: UnsafeMutablePointer<Base>

        @inlinable
        @_lifetime(borrow base)
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the view borrows the caller's storage through this pointer; removal in place needs a mutable address no span offers for a noncopyable base.
        public init(_ base: UnsafeMutablePointer<Base>) {
            unsafe _base = base
        }
    }
}

extension Collection.Remove.View where Base: ~Copyable {

    @inlinable
    public mutating func last() -> Base.Element? {
        let base = unsafe _base
        return unsafe Base.removeLast(&base.pointee)
    }
}
