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
- `Collection.Combinations.Iterator` (struct)
- `Collection.Max` (enum)
- `Collection.Min` (enum)
- `Collection.Pairs` (struct)
- `Collection.Pairs.Iterator` (struct)
- `Collection.Permutations` (struct)
- `Collection.Permutations.Iterator` (struct)
- `Collection.Pieces` (struct)
- `Collection.Place` (struct)
- `Collection.Product` (struct)
- `Collection.Product.Element` (typealias)
- `Collection.Product.Index` (struct)
- `Collection.Protocol` (protocol)
- `Collection.Rotated` (typealias)
- `Collection.Runs` (struct)
- `Collection.Runs.Projected` (struct)
- `Collection.Shares` (struct)
- `Collection.Shares.Element` (typealias)
- `Collection.Shares.Index` (struct)
- `Collection.Slice` (enum)
- `Collection.Slice.Bounded` (struct)
- `Collection.Slice.Protocol` (protocol)
- `Collection.Split` (struct)
- `Collection.Strided` (struct)
- `Collection.Windows` (struct)

### Collection_Test_Support

- `Collection.Fixture` (enum)
- `Collection.Fixture.Source` (struct)
- `Collection.Laws` (enum)
