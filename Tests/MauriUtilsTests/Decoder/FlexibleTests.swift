import XCTest
import MauriUtils

final class FlexibleTests: XCTestCase {
    private struct Review: Decodable {
        @Flexible var stars: Int?
        @Flexible var verified: Bool?
        @Flexible var comment: String?
    }

    private struct Sku: Decodable, LosslessStringConvertible, FlexibleDecodable {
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

    /// Records whether a value was rejected, so one file can hold several invalid values.
    private struct Rejection<Value: FlexibleDecodable>: Decodable {
        let isRejected: Bool

        init(from decoder: any Decoder) throws {
            isRejected = (try? Flexible<Value>(from: decoder)) == nil
        }
    }

    private func decode<T: Decodable>(_ filename: String) throws -> T {
        try FileReader().decodeJSON(
            in: .module,
            from: filename
        )
    }

    func testReadsNativeAndTextValues() throws {
        let reviews: [Review] = try decode("flexibleReviews")

        XCTAssertEqual(
            reviews.map(\.stars),
            [4, 4]
        )
        XCTAssertEqual(
            reviews.map(\.verified),
            [true, true]
        )
        XCTAssertEqual(
            reviews.map(\.comment),
            ["ok", "ok"]
        )
    }

    func testMissingKeysAndNullsAreNil() throws {
        let reviews: [Review] = try decode("flexibleReviewsMissingValues")

        XCTAssertEqual(
            reviews.count,
            2
        )

        for review in reviews {
            XCTAssertNil(review.stars)
            XCTAssertNil(review.verified)
            XCTAssertNil(review.comment)
        }
    }

    func testEmptyTextIsNilExceptForStrings() throws {
        let reviews: [Review] = try decode("flexibleReviewsEmptyText")
        let review = try XCTUnwrap(reviews.first)

        XCTAssertNil(review.stars)
        XCTAssertNil(review.verified)
        XCTAssertEqual(
            review.comment,
            ""
        )
    }

    func testReadsNumbersAsText() throws {
        let values: [Flexible<String>] = try decode("flexibleText")

        XCTAssertEqual(
            values.map(\.wrappedValue),
            ["a", "7", "1.5"]
        )
    }

    func testWholeNumbersWithDecimalsFitIntegers() throws {
        let values: [Flexible<Int>] = try decode("flexibleWholeNumbers")

        XCTAssertEqual(
            values.map(\.wrappedValue),
            [18, 18, 18, 18]
        )
    }

    func testFractionsAndWordsAreNeverIntegers() throws {
        let required: [Rejection<Int>] = try decode("flexibleNotIntegers")
        let optional: [Rejection<Int?>] = try decode("flexibleNotIntegers")

        XCTAssertEqual(
            required.map(\.isRejected),
            [true, true, true]
        )
        XCTAssertEqual(
            optional.map(\.isRejected),
            [true, true, true]
        )
    }

    func testMissingValuesAreRejectedOnlyWhenRequired() throws {
        let required: [Rejection<Int>] = try decode("flexibleMissingIntegers")
        let optional: [Rejection<Int?>] = try decode("flexibleMissingIntegers")

        XCTAssertEqual(
            required.map(\.isRejected),
            [true, true, true]
        )
        XCTAssertEqual(
            optional.map(\.isRejected),
            [false, false, false]
        )
    }

    func testCustomTypesCanConform() throws {
        let product: Product = try decode("flexibleCustomType")

        XCTAssertEqual(
            product.sku.number,
            7
        )
    }
}
