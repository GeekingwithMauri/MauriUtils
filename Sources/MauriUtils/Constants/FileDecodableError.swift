//
//  FileDecodableError.swift
//  
//
//  Created by Mauricio Chirino on 06/12/20.
//

import Foundation

public enum FileDecodableError: Error {
    case missingKey(CodingKey)
    case missingValue(Any.Type)
    case wrongFormat(Any.Type)
    case dataCorrupted(DecodingError.Context)
    case unknown

    static func handleException(basedOn type: Error) -> FileDecodableError {
        guard let parsedError = type as? DecodingError else {
            debugPrint("Unhandled scenario")
            return .unknown
        }

        debugPrint(DecodingFailure(parsedError).description)

        switch parsedError {
        case .keyNotFound(let missingKey, _):
            return .missingKey(missingKey)
        case .valueNotFound(let missingValue, _):
            return .missingValue(missingValue)
        case .typeMismatch(let misMatch, _):
            return .wrongFormat(misMatch)
        case .dataCorrupted(let context):
            return .dataCorrupted(context)
        @unknown default:
            debugPrint("Unhandled scenario")
            return .unknown
        }
    }
}
