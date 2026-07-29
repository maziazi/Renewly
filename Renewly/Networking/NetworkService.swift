//
//  NetworkService.swift
//  Renewly
//

import Foundation

enum HTTPMethod: String {
    case get = "GET", post = "POST", patch = "PATCH", delete = "DELETE"
}

/// One thin wrapper around every Sub0 ABI endpoint. Each `resource` name
/// maps 1:1 to a file in `backend/abi/` — see that folder for the actual
/// spec each call below exercises.
actor NetworkService {
    static let shared = NetworkService()

    private let session = URLSession.shared
    private lazy var decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
    private lazy var encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    func request<T: Decodable>(
        _ resource: String,
        method: HTTPMethod = .post,
        body: Encodable? = nil,
        authorized: Bool = true
    ) async throws -> T {
        var urlRequest = URLRequest(url: APIConfig.baseURL.appendingPathComponent(resource))
        urlRequest.httpMethod = method.rawValue
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if authorized, let token = KeychainService.loadToken() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            urlRequest.httpBody = try encoder.encode(AnyEncodable(body))
        }

        do {
            let (data, response) = try await session.data(for: urlRequest)
            guard let http = response as? HTTPURLResponse else { throw APIError.decoding }

            if http.statusCode == 401 { throw APIError.unauthorized }
            guard (200..<300).contains(http.statusCode) else {
                let message = (try? JSONDecoder().decode([String: String].self, from: data))?["message"]
                throw APIError.server(message ?? "Request failed (\(http.statusCode)).")
            }

            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw APIError.decoding
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.transport(error)
        }
    }
}

/// Lets `request` accept any `Encodable` body without every call site
/// having to specify a concrete generic type twice.
private struct AnyEncodable: Encodable {
    private let encodeFunc: (Encoder) throws -> Void
    init(_ wrapped: Encodable) { self.encodeFunc = wrapped.encode }
    func encode(to encoder: Encoder) throws { try encodeFunc(encoder) }
}
