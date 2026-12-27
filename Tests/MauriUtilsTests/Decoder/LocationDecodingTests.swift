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

    private func decode<T: Decodable>(
        _ filename: String,
        datePattern: String = "yyyy-MM-dd"
    ) throws -> T {
        let path = try XCTUnwrap(Bundle.module.path(
            forResource: filename,
            ofType: "json"
        ))

        return try FileReader().decodeJSON(
            at: path,
            dateDecoding: .pattern(datePattern)
        )
    }

    func testDecodesStringTypedValuesSnakeCaseKeysAndDays() throws {
        let sales: [Sale] = try decode("snakeCaseSales")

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

    func testWrongDatePatternsNameTheField() {
        for pattern in ["dd/MM/yyyy", "garbage", ""] {
            XCTAssertThrowsError(
                try decode(
                    "snakeCaseSales",
                    datePattern: pattern
                ) as [Sale],
                pattern
            ) { error in
                XCTAssertEqual(
                    (error as? DecodingFailure)?.path,
                    "[0].soldOn"
                )
            }
        }
    }

    func testFailureNamesTheOffendingField() {
        XCTAssertThrowsError(try decode("wrongTypeSale") as [StrictSale]) { error in
            XCTAssertEqual(
                (error as? DecodingFailure)?.path,
                "[1].unitPrice"
            )
        }
    }

    func testMissingKeyIsNamed() {
        XCTAssertThrowsError(try decode("missingKeySale") as [StrictSale]) { error in
            XCTAssertEqual(
                (error as? DecodingFailure)?.description,
                "[0].unitPrice: Missing key"
            )
        }
    }

    func testCorruptJSONThrowsDecodingFailure() {
        XCTAssertThrowsError(try decode("corruptJSON") as [StrictSale]) { error in
            XCTAssertTrue(error is DecodingFailure)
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
