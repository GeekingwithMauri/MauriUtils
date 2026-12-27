//
//  FileReader+Location.swift
//  MauriUtils
//

import Foundation

public extension FileReader {
    /// Decodes JSON from a web link or a path on disk. No bundle or resource setup needed.
    ///
    ///     let meals: [Meal] = try FileReader().decodeJSON(at: "https://example.com/calories.json")
    ///     let meals: [Meal] = try FileReader().decodeJSON(at: "~/Downloads/calories.json")
    ///
    /// ponytail: web links load synchronously. Fine for scripts, tests and exercises; use `URLSession` in an app.
    /// - Parameters:
    ///   - location: `http(s)` link, absolute path or `~` path
    ///   - keyDecoding: defaults to `.convertFromSnakeCase`, so `user_id` fills `userId` without `CodingKeys`.
    ///     Pass `.useDefaultKeys` if the model declares snake_case `CodingKeys` of its own
    ///   - dateDecoding: defaults to `.iso8601Flexible`. For day-only values use `.pattern("yyyy-MM-dd")`
    /// - Throws: `DecodingFailure` with the offending path if the content doesn't match the model, or the loading error
    /// - Returns: decoded object
    func decodeJSON<T: Decodable>(
        at location: String,
        keyDecoding: JSONDecoder.KeyDecodingStrategy = .convertFromSnakeCase,
        dateDecoding: JSONDecoder.DateDecodingStrategy = .iso8601Flexible
    ) throws -> T {
        let data = try Data(contentsOf: Self.url(for: location))
        let decoder = Decoder.buildJSONParser(
            for: keyDecoding,
            dateDecoding: dateDecoding
        )

        do {
            return try decoder.decode(
                T.self,
                from: data
            )
        } catch let error as DecodingError {
            throw DecodingFailure(error)
        }
    }
}

extension FileReader {
    static func url(for location: String) -> URL {
        if let link = URL(string: location),
           ["http", "https"].contains(link.scheme?.lowercased()) {
            return link
        }

        return URL(fileURLWithPath: NSString(string: location).expandingTildeInPath)
    }
}

public extension JSONDecoder.DateDecodingStrategy {
    /// Dates in a fixed format, e.g. `.pattern("yyyy-MM-dd")`. Read as UTC, regardless of the device's locale.
    ///
    /// If a value doesn't match the format, or the format itself is invalid, decoding throws and names the field.
    /// Letters are case-sensitive: `MM` is the month and `mm` the minutes, so `yyyy-mm-dd` decodes to a wrong date
    /// without an error.
    static func pattern(_ format: String) -> Self {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = format

        return .formatted(formatter)
    }
}
