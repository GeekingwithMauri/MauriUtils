import XCTest
@testable import MauriUtils

final class FlexibleDateDecodingTests: XCTestCase {
    private struct Stamp: Decodable { let at: Date }

    private func decode(
        _ value: String,
        _ strategy: JSONDecoder.DateDecodingStrategy = .iso8601Flexible
    ) throws -> Date {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = strategy
        return try decoder.decode(
            Stamp.self,
            from: Data(#"{"at":"\#(value)"}"#.utf8)
        ).at
    }

    /// 2024-01-14T08:32:00Z
    private let expected = Date(timeIntervalSince1970: 1_705_221_120)

    func testMatchesBuiltInISO8601ForEverythingItAccepts() throws {
        for value in ["2024-01-14T08:32:00Z", "2024-01-14T09:32:00+01:00", "2024-01-14T03:32:00-05:00"] {
            XCTAssertEqual(
                try decode(value),
                try decode(
                    value,
                    .iso8601
                ),
                value
            )
            XCTAssertEqual(
                try decode(value),
                expected,
                value
            )
        }
    }

    func testAcceptsTimestampWithoutTimeZoneAsUTC() throws {
        XCTAssertEqual(
            try decode("2024-01-14T08:32:00"),
            expected
        )
    }

    func testAcceptsFractionalSeconds() throws {
        // Date stores seconds since 2001 as Double, so compare with a tolerance.
        let half = expected.timeIntervalSince1970 + 0.5
        XCTAssertEqual(
            try decode("2024-01-14T08:32:00.500Z").timeIntervalSince1970,
            half,
            accuracy: 0.001
        )
        XCTAssertEqual(
            try decode("2024-01-14T08:32:00.500").timeIntervalSince1970,
            half,
            accuracy: 0.001
        )
    }

    func testRejectsNonISODates() {
        for value in ["28/08/1989", "2024-01-14", "2024-01-14T08:32:00garbage"] {
            XCTAssertThrowsError(
                try decode(value),
                value
            ) { error in
                guard case DecodingError.dataCorrupted = error else { return XCTFail("Got \(error)") }
            }
        }
    }

    func testFileReaderUsesFlexibleDatesByDefault() throws {
        let stamps: [Stamp] = try FileReader().decodeJSON(
            in: .module,
            from: "datesJSON"
        )
        XCTAssertEqual(
            stamps.map(\.at),
            [expected, expected]
        )
    }

    func testFileReaderHonorsExplicitStrategy() {
        XCTAssertThrowsError(try FileReader().decodeJSON(
            in: .module,
            from: "datesJSON",
            dateDecoding: .iso8601
        ) as [Stamp])
    }
}
