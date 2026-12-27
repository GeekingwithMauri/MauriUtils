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

#### From a link or a path

`decodeJSON(at:)` takes a web link or a file path. It maps `snake_case` keys for you.

```swift
let sales: [Sale] = try FileReader().decodeJSON(at: "https://example.com/sales.json")
let sales: [Sale] = try FileReader().decodeJSON(at: "~/Downloads/sales.json")
```

> Web links load synchronously. Fine for scripts and tests; use `URLSession` in an app.

If the content doesn't match the model, it throws a `DecodingFailure` that names the field:

```
[0].amount: Expected to decode Int but found a string instead.
```

#### Numbers and booleans stored as strings

`@Flexible` reads `18` and `"18"`, `true` and `"true"`. Mark a property optional if the data may lack it.

```swift
struct Review: Decodable {
    @Flexible var userId: Int
    @Flexible var verified: Bool
    @Flexible var stars: Int?
}
```

| JSON for `stars` | `Int?` | `Int` |
| --- | --- | --- |
| `4`, `"4"`, `4.0` or `"4.0"` | `4` | `4` |
| `null`, `""` or no key | `nil` | throws |
| `4.5` or `"four"` | throws | throws |

`String?` keeps `""` as an empty string. To use a `LosslessStringConvertible` type of your own, add `extension Sku: FlexibleDecodable { }`.

#### Dates in a fixed format

```swift
let sales: [Sale] = try FileReader().decodeJSON(
    at: "~/Downloads/sales.json",
    dateDecoding: .pattern("yyyy-MM-dd")   // read as UTC
)
```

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

### Grouping & ranking

| Question | Helper |
| --- | --- |
| Which rows have the largest X? | `sortedDescending(by:)` |
| How much X does each group add up to? | `totals(by:adding:)` |
| How often does each group appear? | `counts(by:)` |

Results are largest first. Ties keep the order in which they first appeared, so output is the same on every run.

A full example, with `sales.json` holding:

```json
[
    {"city": "Quito",  "sold_on": "2024-01-14", "amount": "10", "refunded": "false"},
    {"city": "Lima",   "sold_on": "2024-01-20", "amount": "40", "refunded": "false"},
    {"city": "Quito",  "sold_on": "2024-01-31", "amount": "20", "refunded": "true"},
    {"city": "Bogota", "sold_on": "2024-02-01", "amount": "90", "refunded": "false"}
]
```

```swift
struct Sale: Decodable {
    let city: String
    let soldOn: String
    @Flexible var amount: Int
    @Flexible var refunded: Bool
}

let sales: [Sale] = try FileReader().decodeJSON(at: "~/Downloads/sales.json")
let january = sales.filter { $0.soldOn.hasPrefix("2024-01") }

// Largest sale that wasn't refunded
sales.filter { !$0.refunded }.sortedDescending(by: \.amount).first?.city   // "Bogota"

// City that sold the most in January
january.totals(by: \.city, adding: \.amount).first   // (key: "Lima", total: 40)

// Two cities with the most sales in January
for (city, count) in january.counts(by: \.city).prefix(2) {
    print("\(city) - \(count)")   // Quito - 2, then Lima - 1
}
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
