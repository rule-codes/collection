# collection

Use this package when a type gives multipass, index-based access to its elements, including types that are ~Copyable or hold ~Copyable elements.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/collection", branch: "main")`
- `.product(name: "Collection", package: "collection")`
- `.product(name: "Collection Test Support", package: "collection")`

## Products

- `Collection` (library)
- `Collection Test Support` (library)

## Traits

- `TaggedCollection`
- `Search`
- `Repetition`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Collection

- `Collection` (struct)
- `Collection.Access` (enum)
- `Collection.Access.Random` (protocol)
- `Collection.Bidirectional` (protocol)
- `Collection.Combinations` (struct)
- `Collection.Max` (enum)
- `Collection.Min` (enum)
- `Collection.Permutations` (struct)
- `Collection.Product` (struct)
- `Collection.Protocol` (protocol)
- `Collection.Remove` (enum)
- `Collection.Remove.Last` (protocol)
- `Collection.Remove.View` (struct)
- `Collection.Rotated` (typealias)
- `Collection.Slice` (enum)
- `Collection.Slice.Bounded` (struct)
- `Collection.Slice.Protocol` (protocol)

### Collection_Test_Support

- `Collection.Fixture` (enum)
- `Collection.Fixture.Source` (struct)
