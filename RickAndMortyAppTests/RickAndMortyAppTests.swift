//
//  APIServiceTests.swift
//  RickAndMortyAppTests
//
//  Created for Yassir Take-Home Test
//

import XCTest
@testable import RickAndMortyApp

final class APIServiceTests: XCTestCase {
    var apiService: APIService!
    var session: URLSession!

    override func setUp() {
        super.setUp()
        // Build a URLSession using URLProtocol stub to avoid deprecated init and overriding issues
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [StubURLProtocol.self]
        session = URLSession(configuration: config)
        apiService = APIService(session: session)

        // Reset stub state
        StubURLProtocol.requestHandler = nil
    }

    override func tearDown() {
        apiService = nil
        session = nil
        StubURLProtocol.requestHandler = nil
        super.tearDown()
    }

    func testFetchCharactersSuccess() async throws {
        // Given
        let mockData = """
        {
            "info": {
                "count": 1,
                "pages": 1,
                "next": null,
                "prev": null
            },
            "results": [
                {
                    "id": 1,
                    "name": "Rick Sanchez",
                    "status": "Alive",
                    "species": "Human",
                    "type": "",
                    "gender": "Male",
                    "origin": {"name": "Earth", "url": ""},
                    "location": {"name": "Earth", "url": ""},
                    "image": "https://example.com/image.jpg",
                    "episode": [],
                    "url": "",
                    "created": "2017-11-04T18:48:46.250Z"
                }
            ]
        }
        """.data(using: .utf8)!

        // Set up stub to return 200 with mock data
        StubURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, mockData)
        }

        // When
        let response = try await apiService.fetchCharacters(page: 1)

        // Then
        let resultsCount = await response.results.count
        let firstName = await response.results.first?.name
        XCTAssertEqual(resultsCount, 1)
        XCTAssertEqual(firstName, "Rick Sanchez")
    }

    func testFetchCharactersWithSearch() async throws {
        // Given
        let mockData = """
        {
            "info": {
                "count": 1,
                "pages": 1,
                "next": null,
                "prev": null
            },
            "results": [
                {
                    "id": 1,
                    "name": "Rick Sanchez",
                    "status": "Alive",
                    "species": "Human",
                    "type": "",
                    "gender": "Male",
                    "origin": {"name": "Earth", "url": ""},
                    "location": {"name": "Earth", "url": ""},
                    "image": "https://example.com/image.jpg",
                    "episode": [],
                    "url": "",
                    "created": "2017-11-04T18:48:46.250Z"
                }
            ]
        }
        """.data(using: .utf8)!

        var capturedRequest: URLRequest?

        // Stub to capture request and return data
        StubURLProtocol.requestHandler = { request in
            capturedRequest = request
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, mockData)
        }

        // When
        let response = try await apiService.fetchCharacters(page: 1, name: "Rick")

        // Then
        XCTAssertNotNil(capturedRequest)
        XCTAssertTrue(capturedRequest?.url?.absoluteString.contains("name=Rick") ?? false)
        let resultsCount = await response.results.count
        XCTAssertEqual(resultsCount, 1)
    }
}

// MARK: - URLProtocol Stub

final class StubURLProtocol: URLProtocol {
    // Handler to define per-test behavior
    static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool {
        // Intercept all requests
        return true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }

    override func startLoading() {
        guard let handler = StubURLProtocol.requestHandler else {
            client?.urlProtocol(self, didFailWithError: APIError.invalidResponse)
            return
        }

        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {
        // No-op
    }
}

