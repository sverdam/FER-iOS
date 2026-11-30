//
//  APIClient.swift
//  FER
//
//  Created by MAC on 29/11/26.
//

import Foundation

enum APIConfig {
    static let host = "http://localhost:1337"
}

struct APIClient {
    static let shared = APIClient()

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        return URLSession(configuration: config)
    }()

    func get<T: Decodable>(_ path: String, query: [URLQueryItem] = []) async throws -> T {
        // 1. Armar la URL
        guard var components = URLComponents(string: "\(APIConfig.host)/api/\(path)") else {
            throw URLError(.badURL)
        }
        components.queryItems = query
        guard let url = components.url else { throw URLError(.badURL) }

        // 2. Hacer el request
        let (data, response) = try await session.data(from: url)

        // 3. Revisar el statusCode
        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            print("Error HTTP en \(url): \(response)")
            throw URLError(.badServerResponse)
        }

        // 4. Decodificar
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            print("Error al decodificar: \(error)")
            throw error
        }
    }
}
