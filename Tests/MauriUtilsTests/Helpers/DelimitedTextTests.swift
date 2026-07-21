//
//  DelimitedTextTests.swift
//  MauriUtilsTests
//
//  Created by Mauricio Chirino on 21/07/2026.
//

import XCTest
@testable import MauriUtils

final class DelimitedTextTests: XCTestCase {
    func testLinesDropsBlankLines() {
        // Given
        let text = "a\n\nb\n"
        // When
        let result = DelimitedText.lines(text)
        // Then
        XCTAssertEqual(
            result,
            ["a", "b"]
        )
    }

    func testRowsParsesCSVKeepingEmptyFields() {
        // Given
        let text = "id,name,score\n1,alice,\n2, bob ,42"
        // When
        let result = DelimitedText.rows(text)
        // Then
        XCTAssertEqual(
            result,
            [
                ["id", "name", "score"],
                ["1", "alice", ""],
                ["2", "bob", "42"]
            ]
        )
    }

    func testRowsCustomSeparator() {
        // Given
        let text = "1;2;3"
        // When
        let result = DelimitedText.rows(
            text,
            separator: ";"
        )
        // Then
        XCTAssertEqual(
            result,
            [["1", "2", "3"]]
        )
    }
}
