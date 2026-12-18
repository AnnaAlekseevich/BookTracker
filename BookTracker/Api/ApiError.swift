//
//  ApiError.swift
//  BookTracker
//
//  Created by Anna Alekseyevich on 17/12/2026.
//

import Foundation

enum ApiError: Error {
    case invalidURL
    case invalidResponse
    case httpsStatus(Int)
    case decoding(Error)
}


extension ApiError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL: "Invalid request URL."
        case .invalidResponse: "The server returned an invalid response."
        case .httpsStatus(let code): "Server error (\(code))."
        case .decoding: "Couldn't read data from the server."
        }
    }
}
