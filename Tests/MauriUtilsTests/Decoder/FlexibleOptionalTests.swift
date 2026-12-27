import XCTest
import MauriUtils

final class FlexibleOptionalTests: XCTestCase {
    private struct Review: Decodable {
        @Flexible var stars: Int?
        @Flexible var verified: Bool?
        @Flexible var comment: String?
    }

    private struct Sku: Decodable, Equatable, LosslessStringConvertible, FlexibleDecodable {
        let number: Int
        var description: String { "SKU-\(number)" }

        init?(_ description: String) {
            guard description.hasPrefix("SKU-"),
                  let number = Int(description.dropFirst(4)) else {
                return nil
            }

            self.number = number
        }
    }

    private struct Product: Decodable {
        @Flexible var sku: Sku
    }

    private func decode<T: Decodable>(_ json: String) throws -> T {
        try JSONDecoder().decode(
            T.self,
            from: Data(json.utf8)
        )
    }

    func testReadsNativeAndTextValues() throws {
        for json in [
            #"{"stars": 4, "verified": true, "comment": "ok"}"#,
            #"{"stars": "4", "verified": "true", "comment": "ok"}"#
        ] {
            let review: Review = try decode(json)

            XCTAssertEqual(
                review.stars,
                4
            )
            XCTAssertEqual(
                review.verified,
                true
            )
            XCTAssertEqual(
                review.comment,
                "ok"
            )
        }
    }

    func testMissingKeysAndNullsAreNil() throws {
        for json in ["{}", #"{"stars": null, "verified": null, "comment": null}"#] {
            let review: Review = try decode(json)

            XCTAssertNil(review.stars)
            XCTAssertNil(review.verified)
            XCTAssertNil(review.comment)
        }
    }

    func testEmptyTextIsNilExceptForStrings() throws {
        let review: Review = try decode(#"{"stars": "", "verified": " ", "comment": ""}"#)

        XCTAssertNil(review.stars)
        XCTAssertNil(review.verified)
        XCTAssertEqual(
            review.comment,
            ""
        )
    }

    func testUnconvertibleTextStillThrows() {
        XCTAssertThrowsError(try decode(#"{"stars": "four"}"#) as Review)
        XCTAssertThrowsError(try decode(#"{"stars": 4.5}"#) as Review)
    }

    func testCustomTypesCanConform() throws {
        let product: Product = try decode(#"{"sku": "SKU-7"}"#)

        XCTAssertEqual(
            product.sku.number,
            7
        )
    }
}
