//
//  APIError.swift
//  Renewly
//

import Foundation

enum APIError: LocalizedError {
    case unauthorized
    case server(String)
    case decoding
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .unauthorized: "Your session expired. Please sign in again."
        case .server(let message): message
        case .decoding: "Couldn't understand the server's response."
        case .transport(let error): error.localizedDescription
        }
    }
}
