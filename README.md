![Swift](https://github.com/mchirino89/MauriUtils/workflows/Swift/badge.svg?branch=main)
[![GitHub license](https://img.shields.io/github/license/mchirino89/MauriUtils?style=flat-square)](https://github.com/mchirino89/MauriUtils/blob/main/LICENSE)
[![Twitter](https://img.shields.io/twitter/url?url=https%3A%2F%2Ftwitter.com%2FChirino89M)](https://twitter.com/intent/tweet?text=Wow:&url=https%3A%2F%2Fgithub.com%2Fmchirino89%2FMauriUtils)

# MauriUtils

A tiny, zero-dependency Swift package of the helpers you end up rewriting in every project: file decoding, collection math, and a lightweight MVVM binding primitive.

- **Platforms:** iOS 18+ / macOS 10.15+
- **Swift tools:** 6.0+

## Installation

Swift Package Manager. Add it in Xcode via **File → Add Packages…** with `https://github.com/mchirino89/MauriUtils`, or in your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/mchirino89/MauriUtils", from: "3.0.0")
]
```

## What's inside

### File reading & decoding

`FileReader` reads bundled or on-disk files and decodes JSON/plist straight into your `Decodable` models.

```swift
let reader = FileReader()

// Raw data from the app bundle (defaults to .json)
let data = reader.read(from: "config")

// Decode a bundled JSON file in one call
let user: User = try reader.decodeJSON(from: "user")

// Dates default to .iso8601Flexible: "2024-01-14T08:32:00Z", "...00.500Z" and
// zone-less "2024-01-14T08:32:00" (read as UTC). Pass any other strategy to override.
let strict: User = try reader.decodeJSON(from: "user", dateDecoding: .iso8601)

// Decode a bundled plist
let settings: Settings = try reader.decodePlist(from: "Settings")

// Read a UTF-8 text file at an absolute path
let raw = reader.readText(atPath: "/tmp/interview.csv")
```

Need finer control? `JSONDecodable.map` and `PlistDecodable.map` decode raw `Data` with custom key/date strategies:

```swift
let model: Model = try JSONDecodable.map(input: data,
                                         with: .convertFromSnakeCase,
                                         dateDecoding: .iso8601)
```

Both throw `DecodeException` (`.notFound` / `.unparseable`) so failures are explicit.

### Delimited text (CSV & friends)

`DelimitedText` splits plain-text datasets into lines or trimmed field rows.

```swift
DelimitedText.lines(raw)              // non-empty lines
DelimitedText.rows(raw)               // comma-separated fields
DelimitedText.rows(raw, separator: "\t")
```

> Naive splitter — no quoted-field/embedded-delimiter handling. Fine for clean datasets; reach for a real RFC-4180 parser if your cells contain quoted commas.

### Sequence & Array helpers

```swift
[3.0, 4.0, 5.0].average             // 4.0
[1, 2, 2, 3].numberOfOccurrences(of: 2)   // 2
[1, 2, 3, 4].count(where: { $0 > 2 })     // 2
[1, 2, 3].sum                       // 6

[Int].generateRandomElements(arraySize: 5)

var list = [1, 2, 3]
list.rearrange(from: 0, to: 2)      // [2, 3, 1]
list.mergeElements(newElements: [3, 4])   // [2, 3, 1, 4] (dedupes)
list.removing(2)                    // returns a copy without 2
list.isSingleElement                // false
```

### MVVM binding

`Dynamic<T>` is a minimal observable box; `DataSource<T>` wraps a dynamic array for table/collection views.

```swift
let name = Dynamic("")
name.update { print("changed to \($0)") }
name.value = "Mauricio"   // fires the listener

let source = DataSource<Row>()
source.data.update { rows in /* reload UI */ }
```

### Main-thread helper

```swift
executeMainThreadUpdate {
    // runs now if already on main, otherwise dispatched to it
}
```

The closure is `@Sendable`: capture Sendable values, not a non-Sendable `self`.

## Contributing

Pull requests welcome — I'll happily review them. Thanks!
