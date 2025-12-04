//
//  CharacterListViewModelTests.swift
//  RickAndMortyAppTests
//
//  Created for Yassir Take-Home Test
//

import XCTest
@testable import RickAndMortyApp

@MainActor
final class CharacterListViewModelTests: XCTestCase {
    var viewModel: CharacterListViewModel!
    var mockAPIService: MockAPIService!
    
    override func setUp() {
        super.setUp()
        mockAPIService = MockAPIService()
        viewModel = CharacterListViewModel(apiService: mockAPIService)
    }
    
    override func tearDown() {
        viewModel = nil
        mockAPIService = nil
        super.tearDown()
    }
    
    func testLoadCharactersSuccess() async {
        // Given
        let expectedCharacters = [
            Character(
                id: 1,
                name: "Rick Sanchez",
                status: "Alive",
                species: "Human",
                type: "",
                gender: "Male",
                origin: Character.Location(name: "Earth", url: ""),
                location: Character.Location(name: "Earth", url: ""),
                image: "https://example.com/image.jpg",
                episode: [],
                url: "",
                created: ""
            )
        ]
        
        mockAPIService.mockResponse = CharacterResponse(
            info: CharacterResponse.Info(
                count: 1,
                pages: 1,
                next: nil,
                prev: nil
            ),
            results: expectedCharacters
        )
        
        // When
        await viewModel.loadCharacters()
        
        // Then
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(viewModel.characters.count, 1)
        XCTAssertEqual(viewModel.characters.first?.name, "Rick Sanchez")
    }
    
    func testLoadCharactersFailure() async {
        // Given
        mockAPIService.shouldFail = true
        mockAPIService.mockError = APIError.networkError(NSError(domain: "Test", code: -1))
        
        // When
        await viewModel.loadCharacters()
        
        // Then
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertTrue(viewModel.characters.isEmpty)
    }
    
    func testSearchCharacters() async {
        // Given
        let expectedCharacters = [
            Character(
                id: 1,
                name: "Rick Sanchez",
                status: "Alive",
                species: "Human",
                type: "",
                gender: "Male",
                origin: Character.Location(name: "Earth", url: ""),
                location: Character.Location(name: "Earth", url: ""),
                image: "https://example.com/image.jpg",
                episode: [],
                url: "",
                created: ""
            )
        ]
        
        mockAPIService.mockResponse = CharacterResponse(
            info: CharacterResponse.Info(
                count: 1,
                pages: 1,
                next: nil,
                prev: nil
            ),
            results: expectedCharacters
        )
        
        // When
        viewModel.searchText = "Rick"
        viewModel.searchCharacters()
        
        // Wait for debounce
        try? await Task.sleep(nanoseconds: 600_000_000)
        
        // Then
        XCTAssertEqual(mockAPIService.lastSearchQuery, "Rick")
    }
}

// MARK: - Mock APIService

class MockAPIService: APIServiceProtocol {
    var mockResponse: CharacterResponse?
    var mockError: Error?
    var shouldFail = false
    var lastSearchQuery: String?
    
    func fetchCharacters(page: Int, name: String?) async throws -> CharacterResponse {
        lastSearchQuery = name
        
        if shouldFail, let error = mockError {
            throw error
        }
        
        if let response = mockResponse {
            return response
        }
        
        throw APIError.invalidResponse
    }
}

