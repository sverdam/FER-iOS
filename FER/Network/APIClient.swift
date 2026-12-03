//
//  APIClient.swift
//  FER
//
//  Created by MAC on 29/11/26.
//

import Foundation

enum APIConfig {
    static let host = "https://fer-api-l2en.onrender.com"
}

struct APIClient {
    static let shared = APIClient()

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.urlCache = nil
        return URLSession(configuration: config)
    }()

    func get<T: Decodable>(_ path: String, query: [URLQueryItem] = []) async throws -> T {
        // Armar la URL
        guard var components = URLComponents(string: "\(APIConfig.host)/api/\(path)") else {
            throw URLError(.badURL)
        }
        components.queryItems = query
        guard let url = components.url else { throw URLError(.badURL) }

        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")

        let (data, response) = try await session.data(for: request)

        // Revisar el statusCode
        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            print("Error HTTP en \(url): \(response)")
            throw URLError(.badServerResponse)
        }

        // Decodificar
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            print("Error al decodificar: \(error)")
            throw error
        }
    }
}
