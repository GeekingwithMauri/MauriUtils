# Toolchain warm-up

Paste into `main.swift` of an executable SPM target that depends on **MauriUtils** and
**DataStructures**, then run. Uses zero external files — if it prints, your environment,
both libraries, and the parsers are all live before the call starts.

```swift
import Foundation
import MauriUtils
import DataStructures

// MARK: - Model
struct Person: Decodable {
    let name: String
    let score: Double
}

// MARK: - 1. JSON path (MauriUtils decode + Sequence.average)
let jsonInput = """
[
  { "name": "alice", "score": 91 },
  { "name": "bob",   "score": 72 },
  { "name": "cora",  "score": 88 }
]
""".data(using: .utf8)!

let people: [Person] = try JSONDecodable.map(input: jsonInput)
let scores = people.map(\.score)
print("people:", people.count, "| avg score:", scores.average)

// MARK: - 2. CSV path (MauriUtils DelimitedText)
let csv = """
id,name,score
1,alice,91
2,bob,72
3,cora,88
"""

let rows = DelimitedText.rows(csv)
let header = rows.first ?? []
let body = rows.dropFirst()
print("csv header:", header, "| data rows:", body.count)

// MARK: - 3. Prove DataStructures links too
let queue = Queue<Int>()
queue.enqueue(1)
queue.enqueue(2)
print("queue dequeue:", queue.dequeue() ?? -1)
```

Expected output:

```
people: 3 | avg score: 83.66666666666667
csv header: ["id", "name", "score"] | data rows: 3
queue dequeue: 1
```

## When they hand you an actual file

```swift
let reader = FileReader()

// Loose file dropped on disk (fastest — read it where it landed):
let jsonData = reader.readAt(url: "/absolute/path/input.json")!
let records: [Person] = try JSONDecodable.map(input: jsonData)

let csvText = reader.readText(atPath: "/absolute/path/input.csv")!
let table = DelimitedText.rows(csvText)

// Pre-placed as a bundled resource in your target instead:
let bundled: [Person] = try reader.decodeJSON(from: "input")   // no extension
```
