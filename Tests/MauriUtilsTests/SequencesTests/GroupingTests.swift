import XCTest
@testable import MauriUtils

final class GroupingTests: XCTestCase {
    private struct Sale: Equatable {
        let city: String
        let amount: Int
    }

    private let sales = [
        Sale(city: "Quito", amount: 10),
        Sale(city: "Lima", amount: 40),
        Sale(city: "Quito", amount: 20),
        Sale(city: "Bogota", amount: 30),
        Sale(city: "Lima", amount: 5)
    ]

    func testTotalsAddUpPerGroupLargestFirst() {
        let totals = sales.totals(
            by: \.city,
            adding: \.amount
        )

        // Quito and Bogota tie at 30: Quito appeared first
        XCTAssertEqual(
            totals.map(\.key),
            ["Lima", "Quito", "Bogota"]
        )
        XCTAssertEqual(
            totals.map(\.total),
            [45, 30, 30]
        )
    }

    func testCountsTiesKeepFirstAppearance() {
        let counts = sales.counts(by: \.city)

        XCTAssertEqual(
            counts.map(\.key),
            ["Quito", "Lima", "Bogota"]
        )
        XCTAssertEqual(
            counts.map(\.total),
            [2, 2, 1]
        )
    }

    func testTiesStayInOrderAcrossManyGroups() {
        let keys = Array(0..<500)

        XCTAssertEqual(
            keys.counts { $0 }.map(\.key),
            keys
        )
    }

    func testSortedDescendingKeepsOriginalOrderOnTies() {
        let words = ["bb", "a", "cc", "ddd", "e"]

        XCTAssertEqual(
            words.sortedDescending(by: \.count),
            ["ddd", "bb", "cc", "a", "e"]
        )
    }

    func testEmptySequence() {
        XCTAssertTrue([String]().counts { $0 }.isEmpty)
    }
}
