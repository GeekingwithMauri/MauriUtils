//
//  Flexible.swift
//  MauriUtils
//

import Foundation

/// Decodes a value whether the JSON holds it natively or as a string: `18` and `"18"`, `true` and `"true"`.
///
///     struct Meal: Decodable {
///         @Flexible var userId: Int
///         @Flexible var favorite: Bool
///     }
///
/// Text that can't be converted (`"abc"` as `Int`), `null` and missing keys still throw. Optionals aren't supported.
@propertyWrapper
public struct Flexible<Value: Decodable & LosslessStringConvertible>: Decodable {
    public var wrappedValue: Value

    public init(wrappedValue: Value) {
        self.wrappedValue = wrappedValue
    }

    public init(from decoder: any Swift.Decoder) throws {
        let container = try decoder.singleValueContainer()

        do {
            wrappedValue = try container.decode(Value.self)
        } catch {
            guard let text = Self.text(in: container),
                  let converted = Value(text) else {
                throw error
            }

            wrappedValue = converted
        }
    }

    private static func text(in container: any SingleValueDecodingContainer) -> String? {
        if let string = try? container.decode(String.self) {
            return string.trimmingCharacters(in: .whitespaces)
        }

        if let integer = try? container.decode(Int.self) {
            return String(integer)
        }

        return (try? container.decode(Double.self)).map { String($0) }
    }
}

extension Flexible: Equatable where Value: Equatable { }
extension Flexible: Hashable where Value: Hashable { }
extension Flexible: Sendable where Value: Sendable { }
