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
///         @Flexible var rating: Double?
///     }
///
/// - An optional is `nil` when the key is missing, the value is `null`, or the text is empty.
///   The exception is `String?`, which keeps empty text as `""`.
/// - A non-optional throws in those cases.
/// - A whole number with decimals (`18.0` or `"18.0"`) fits an `Int`. One with a fraction (`18.5`) throws.
/// - Text that can't be converted (`"abc"` as `Int` or `Int?`) always throws, so bad data isn't mistaken for missing data.
@propertyWrapper
public struct Flexible<Value: FlexibleDecodable>: Decodable {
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
                  let converted = Value.converted(from: text) else {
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

public extension KeyedDecodingContainer {
    /// Lets a missing key become `nil`. Swift's generated `init(from:)` picks this overload for optional `@Flexible`
    /// properties; without it, a missing key would throw.
    func decode<Wrapped: FlexibleDecodable>(
        _ type: Flexible<Wrapped?>.Type,
        forKey key: Key
    ) throws -> Flexible<Wrapped?> {
        try decodeIfPresent(
            type,
            forKey: key
        ) ?? Flexible(wrappedValue: nil)
    }
}

/// A type `@Flexible` can read from text. Numbers, `Bool`, `String` and their optionals already conform.
///
/// Any `LosslessStringConvertible` type of yours can join without extra code:
///
///     extension Sku: FlexibleDecodable { }
public protocol FlexibleDecodable: Decodable {
    /// - Parameter text: the value as text, trimmed
    /// - Returns: `nil` if the text can't be converted
    static func converted(from text: String) -> Self?
}

public extension FlexibleDecodable where Self: LosslessStringConvertible {
    static func converted(from text: String) -> Self? {
        Self(text)
    }
}

public extension FlexibleDecodable where Self: FixedWidthInteger {
    /// Accepts whole numbers written with decimals (`"18.0"`), as `JSONDecoder` does for `18.0`. `"18.5"` is rejected.
    static func converted(from text: String) -> Self? {
        Self(text) ?? Double(text).flatMap(Self.init(exactly:))
    }
}

extension Optional: FlexibleDecodable where Wrapped: FlexibleDecodable {
    public static func converted(from text: String) -> Wrapped?? {
        if text.isEmpty {
            return .some(nil)
        }

        return Wrapped.converted(from: text).map { .some($0) }
    }
}

extension Bool: FlexibleDecodable { }
extension String: FlexibleDecodable { }
extension Double: FlexibleDecodable { }
extension Float: FlexibleDecodable { }
extension Int: FlexibleDecodable { }
extension Int8: FlexibleDecodable { }
extension Int16: FlexibleDecodable { }
extension Int32: FlexibleDecodable { }
extension Int64: FlexibleDecodable { }
extension UInt: FlexibleDecodable { }
extension UInt8: FlexibleDecodable { }
extension UInt16: FlexibleDecodable { }
extension UInt32: FlexibleDecodable { }
extension UInt64: FlexibleDecodable { }
