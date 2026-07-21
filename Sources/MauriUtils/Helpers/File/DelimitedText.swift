//
//  DelimitedText.swift
//  MauriUtils
//
//  Created by Mauricio Chirino on 21/07/2026.
//

import Foundation

public extension FileReader {
    /// Reads a UTF-8 text file at an absolute path as a `String`.
    /// - Parameter path: absolute file path (e.g. an interview dataset dropped on disk)
    /// - Returns: file contents, or `nil` if it doesn't exist / isn't valid UTF-8
    func readText(atPath path: String) -> String? {
        guard let data = readAt(url: path) else {
            return nil
        }

        return String(
            data: data,
            encoding: .utf8
        )
    }
}

/// Parses delimited plain-text datasets (CSV and friends).
public struct DelimitedText {
    /// Splits raw text into non-empty lines.
    /// - Parameter text: raw file contents
    /// - Returns: lines with blank ones dropped
    public static func lines(_ text: String) -> [String] {
        text
            .split(whereSeparator: \.isNewline)
            .map(String.init)
    }

    /// Parses delimited text into rows of trimmed fields.
    /// ponytail: naive split — no quoted fields or embedded delimiters. Write an RFC-4180
    /// parser only if the dataset actually contains quoted commas / newlines-in-a-cell.
    /// - Parameters:
    ///   - text: raw file contents
    ///   - separator: field delimiter. Defaults to `,` (CSV)
    /// - Returns: rows, each an array of fields (empty fields preserved)
    public static func rows(
        _ text: String,
        separator: Character = ","
    ) -> [[String]] {
        lines(text).map { line in
            line
                .split(
                    separator: separator,
                    omittingEmptySubsequences: false
                )
                .map { $0.trimmingCharacters(in: .whitespaces) }
        }
    }
}
