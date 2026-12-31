# projection

Use this package when you need to map a view volume in three dimensions onto normalised coordinates: a perspective frustum, where things shrink with distance, or an orthographic box, where they do not.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/projection", branch: "main")`
- `.product(name: "Projection", package: "projection")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Projection` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Projection

- `Projection` (struct)
- `Projection.Depth` (enum)
- `Projection.Error` (enum)
- `Projection.Kind` (enum)
- `Projection.Viewport` (struct)
