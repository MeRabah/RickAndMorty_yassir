//
//  APIService.swift
//  RickAndMortyApp
//
//  Created for Yassir Take-Home Test
//

import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingError
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .decodingError:
            return "Failed to decode response"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}

protocol APIServiceProtocol {
    func fetchCharacters(page: Int, name: String?) async throws -> CharacterResponse
}

class APIService: APIServiceProtocol {
    static let shared = APIService()
    
    private let baseURL = "https://rickandmortyapi.com/api"
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func fetchCharacters(page: Int, name: String? = nil) async throws -> CharacterResponse {
        var components = URLComponents(string: "\(baseURL)/character")
        var queryItems = [URLQueryItem(name: "page", value: "\(page)")]
        
        if let name = name, !name.isEmpty {
            queryItems.append(URLQueryItem(name: "name", value: name))
        }
        
        components?.queryItems = queryItems
        
        guard let url = components?.url else {
            throw APIError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                throw APIError.invalidResponse
            }
            
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            let characterResponse = try decoder.decode(CharacterResponse.self, from: data)
            return characterResponse
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
}

