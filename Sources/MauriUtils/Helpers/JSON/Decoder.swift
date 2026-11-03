//
//  Decoder.swift
//  
//
//  Created by Mauricio Chirino on 28/12/20.
//

import Foundation

struct Decoder {
    /// Assembles custom `JSONDecoder` object
    /// - Parameters:
    ///   - keyDecoding: decoding strategy for JSON type
    ///   - dateDecoding: date decoding strategy
    /// - Returns: customized `JSONDecoder` object
    static func buildJSONParser(
        for keyDecoding: JSONDecoder.KeyDecodingStrategy,
        dateDecoding: JSONDecoder.DateDecodingStrategy
    ) -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = keyDecoding
        decoder.dateDecodingStrategy = dateDecoding

        return decoder
    }
}

public extension JSONDecoder.DateDecodingStrategy {
    /// ISO 8601, accepting more shapes than `.iso8601`:
    /// - `2024-01-14T08:32:00Z` / `+01:00` (exactly what `.iso8601` accepts, decoded identically)
    /// - `2024-01-14T08:32:00.123Z` (fractional seconds)
    /// - `2024-01-14T08:32:00` (no time zone, read as UTC)
    ///
    /// ponytail: builds formatters per value; cache them if decoding very large files gets slow.
    static var iso8601Flexible: Self {
        .custom { decoder in
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)
            // Zone-less input is retried with "Z" appended. ISO8601DateFormatter's own zone-less mode
            // ignores trailing text ("08:32:00 +0500" would silently become UTC), so it isn't used.
            for candidate in [string, string + "Z"] {
                for options: ISO8601DateFormatter.Options in [[.withInternetDateTime],  // what `.iso8601` uses
                                                              [.withInternetDateTime, .withFractionalSeconds]] {
                    let formatter = ISO8601DateFormatter()
                    formatter.formatOptions = options
                    if let date = formatter.date(from: candidate) { return date }
                }
            }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Expected date string to be ISO8601-formatted."
            )
        }
    }
}
