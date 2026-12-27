import XCTest
@testable import MauriUtils

final class LocationDecodingTests: XCTestCase {
    private struct Sale: Decodable {
        let soldOn: Date
        @Flexible var unitPrice: Int
        @Flexible var refunded: Bool
    }

    private struct StrictSale: Decodable {
        let unitPrice: Int
    }

    private var file: URL!

    override func setUp() {
        super.setUp()
        file = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).json")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: file)
        file = nil
        super.tearDown()
    }

    private func decode<T: Decodable>(_ json: String) throws -> T {
        try Data(json.utf8).write(to: file)

        return try FileReader().decodeJSON(
            at: file.path,
            dateDecoding: .pattern("yyyy-MM-dd")
        )
    }

    func testDecodesStringTypedValuesSnakeCaseKeysAndDays() throws {
        let sales: [Sale] = try decode("""
            [
                {"sold_on": "2024-01-14", "unit_price": "18", "refunded": "true"},
                {"sold_on": "2024-01-14", "unit_price": 18, "refunded": false}
            ]
        """)

        XCTAssertEqual(
            sales.map(\.unitPrice),
            [18, 18]
        )
        XCTAssertEqual(
            sales.map(\.refunded),
            [true, false]
        )
        XCTAssertEqual(
            sales[0].soldOn,
            Date(timeIntervalSince1970: 1_705_190_400)
        )
    }

    func testFlexibleReadsNumbersAsText() throws {
        let values = try JSONDecoder().decode(
            [Flexible<String>].self,
            from: Data(#"["a", 7, 1.5]"#.utf8)
        )

        XCTAssertEqual(
            values.map(\.wrappedValue),
            ["a", "7", "1.5"]
        )
    }

    func testFlexibleRejectsWhatItCannotConvert() {
        for value in [#""abc""#, #""""#, "null", "1.5"] {
            XCTAssertThrowsError(
                try JSONDecoder().decode(
                    [Flexible<Int>].self,
                    from: Data("[\(value)]".utf8)
                ),
                value
            )
        }
    }

    func testFailureNamesTheOffendingField() {
        XCTAssertThrowsError(try decode(#"[{"unit_price": 1}, {"unit_price": "2"}]"#) as [StrictSale]) { error in
            let failure = error as? DecodingFailure
            XCTAssertEqual(
                failure?.path,
                "[1].unitPrice"
            )
        }
    }

    func testMissingKeyIsNamed() {
        XCTAssertThrowsError(try decode("[{}]") as [StrictSale]) { error in
            XCTAssertEqual(
                (error as? DecodingFailure)?.description,
                "[0].unitPrice: Missing key"
            )
        }
    }

    func testMissingFileThrows() {
        XCTAssertThrowsError(try FileReader().decodeJSON(at: "/nope/missing.json") as [StrictSale])
    }

    func testLocationResolution() {
        XCTAssertEqual(
            FileReader.url(for: "https://example.com/a.json").scheme,
            "https"
        )
        XCTAssertTrue(FileReader.url(for: "/tmp/my file.json").isFileURL)
        XCTAssertFalse(FileReader.url(for: "~/a.json").path.contains("~"))
    }
}
