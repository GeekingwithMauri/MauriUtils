//
//  DecodingFailure.swift
//  MauriUtils
//

import Foundation

/// A decoding error that says *where* it happened.
///
///     do {
///         let sales: [Sale] = try FileReader().decodeJSON(at: "~/Downloads/sales.json")
///     } catch {
///         print(error)   // [0].unitPrice: Expected to decode Int but found a string instead.
///     }
public struct DecodingFailure: Error, Equatable, CustomStringConvertible {
    /// Location of the offending value, e.g. `[0].unitPrice`. Empty when it's the document's root
    public let path: String
    public let reason: String

    public var description: String {
        path.isEmpty ? reason : "\(path): \(reason)"
    }

    init(_ error: DecodingError) {
        switch error {
        case .keyNotFound(
            let key,
            let context
        ):
            path = (context.codingPath + [key]).readablePath
            reason = "Missing key"
        case .valueNotFound(
            _,
            let context
        ), .typeMismatch(
            _,
            let context
        ), .dataCorrupted(let context):
            path = context.codingPath.readablePath
            reason = context.debugDescription
        @unknown default:
            path = ""
            reason = String(describing: error)
        }
    }
}

extension Array where Element == any CodingKey {
    /// `[Index 0, unitPrice]` as `[0].unitPrice`
    var readablePath: String {
        reduce(into: "") { path, key in
            if let index = key.intValue {
                path += "[\(index)]"
            } else {
                path += path.isEmpty ? key.stringValue : ".\(key.stringValue)"
            }
        }
    }
}
