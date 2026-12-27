import XCTest
import MauriUtils

/// Keeps the README's grouping example honest.
final class ReadmeExampleTests: XCTestCase {
    private struct Sale: Decodable {
        let city: String
        let soldOn: String
        @Flexible var amount: Int
        @Flexible var refunded: Bool
    }

    func testSalesExample() throws {
        let path = try XCTUnwrap(Bundle.module.path(
            forResource: "sales",
            ofType: "json"
        ))
        let sales: [Sale] = try FileReader().decodeJSON(at: path)
        let january = sales.filter { $0.soldOn.hasPrefix("2024-01") }

        XCTAssertEqual(
            sales.filter { !$0.refunded }.sortedDescending(by: \.amount).first?.city,
            "Bogota"
        )

        let best = january.totals(
            by: \.city,
            adding: \.amount
        ).first
        XCTAssertEqual(
            best?.key,
            "Lima"
        )
        XCTAssertEqual(
            best?.total,
            40
        )

        XCTAssertEqual(
            january.counts(by: \.city).prefix(2).map { "\($0.key) - \($0.total)" },
            ["Quito - 2", "Lima - 1"]
        )
    }
}
