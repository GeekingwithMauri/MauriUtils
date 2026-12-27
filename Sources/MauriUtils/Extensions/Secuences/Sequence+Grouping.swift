//
//  Sequence+Grouping.swift
//  MauriUtils
//

/// Results are always largest first, and ties keep the order in which they first appeared in the sequence.
public extension Sequence {
    /// Groups elements by key and adds up an amount per group.
    ///
    ///     sales.totals(by: \.city, adding: \.amount).first
    ///
    /// - Parameters:
    ///   - key: what to group by
    ///   - amount: what each element contributes to its group
    /// - Returns: one entry per group. O(n + g log g), with g being the number of groups
    func totals<Key: Hashable, Total: AdditiveArithmetic & Comparable>(
        by key: (Element) -> Key,
        adding amount: (Element) -> Total
    ) -> [(key: Key, total: Total)] {
        var positions: [Key: Int] = [:]
        var groups: [(key: Key, total: Total)] = []

        for element in self {
            let group = key(element)

            if let position = positions[group] {
                groups[position].total += amount(element)
            } else {
                positions[group] = groups.count
                groups.append((group, amount(element)))
            }
        }

        return groups.sortedDescending { $0.total }
    }

    /// Groups elements by key and counts how many fall in each group.
    ///
    ///     sales.counts(by: \.product).prefix(3)
    ///
    /// - Parameter key: what to group by
    /// - Returns: one entry per group
    func counts<Key: Hashable>(by key: (Element) -> Key) -> [(key: Key, total: Int)] {
        totals(
            by: key,
            adding: { _ in 1 }
        )
    }

    /// Sorts elements from largest to smallest value.
    ///
    ///     sales.sortedDescending(by: \.amount).prefix(3)
    ///
    /// - Parameter value: what to compare
    /// - Returns: sorted elements
    func sortedDescending<Value: Comparable>(by value: (Element) -> Value) -> [Element] {
        // `sorted` doesn't document stability, so the original position breaks ties explicitly.
        enumerated()
            .map { (offset: $0.offset, element: $0.element, value: value($0.element)) }
            .sorted { lhs, rhs in
                lhs.value == rhs.value ? lhs.offset < rhs.offset : lhs.value > rhs.value
            }
            .map(\.element)
    }
}
