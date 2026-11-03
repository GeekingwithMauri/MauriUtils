//
//  SyntacticSugarTestCases.swift
//
//
//  Created by Mauricio Chirino on 04/01/21.
//

import XCTest
@testable import MauriUtils

/// Closures never capture `self`, so they satisfy `executeMainThreadUpdate`'s `@Sendable` requirement.
final class SyntacticSugarTestCases: XCTestCase {
    /// ponytail: unchecked because only the main thread touches it; use Mutex once the package targets macOS 15.
    private final class Flag: @unchecked Sendable { var value = false }

    func testSafelyBackgroundThreadUpdate() async {
        // Nonisolated async tests run on the global executor, i.e. off the main thread.
        let ranOnMain = await withCheckedContinuation { continuation in
            // Given
            XCTAssertFalse(
                Thread.isMainThread,
                "Precondition: start off the main thread"
            )

            // When
            executeMainThreadUpdate { continuation.resume(returning: Thread.isMainThread) }
        }

        // Then
        XCTAssertTrue(ranOnMain)
    }

    func testDirectMainThreadRun() {
        // Given: XCTest runs synchronous tests on the main thread
        let ranOnMain = Flag()

        // When
        executeMainThreadUpdate { ranOnMain.value = Thread.isMainThread }

        // Then: already set on return, so it ran synchronously on main
        XCTAssertTrue(ranOnMain.value)
    }
}
