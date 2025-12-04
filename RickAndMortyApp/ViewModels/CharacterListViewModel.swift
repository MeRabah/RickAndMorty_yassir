//
//  CharacterListViewModel.swift
//  RickAndMortyApp
//
//  Created for Yassir Take-Home Test
//

import Foundation
import SwiftUI
import Combine

@MainActor
class CharacterListViewModel: ObservableObject {
    @Published var characters: [Character] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var hasMorePages = true
    
    private let apiService: APIServiceProtocol
    private var currentPage = 1
    private var totalPages = 1
    private var searchTask: Task<Void, Never>?
    
    init(apiService: APIServiceProtocol) {
        self.apiService = apiService
    }
    
    convenience init() {
        self.init(apiService: APIService.shared)
    }
    
    func loadCharacters() async {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await apiService.fetchCharacters(
                page: currentPage,
                name: searchText.isEmpty ? nil : searchText
            )
            
            if currentPage == 1 {
                characters = response.results
            } else {
                characters.append(contentsOf: response.results)
            }
            
            totalPages = response.info.pages
            hasMorePages = response.info.next != nil
            
        } catch {
            errorMessage = error.localizedDescription
            if currentPage == 1 {
                characters = []
            }
        }
        
        isLoading = false
    }
    
    func loadMoreCharactersIfNeeded(currentItem: Character?) {
        guard let currentItem = currentItem,
              let index = characters.firstIndex(where: { $0.id == currentItem.id }),
              index >= characters.count - 5,
              hasMorePages,
              !isLoading else {
            return
        }
        
        currentPage += 1
        Task {
            await loadCharacters()
        }
    }
    
    func searchCharacters() {
        searchTask?.cancel()
        
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 second delay
            
            guard !Task.isCancelled else { return }
            
            currentPage = 1
            hasMorePages = true
            await loadCharacters()
        }
    }
    
    func refresh() async {
        currentPage = 1
        hasMorePages = true
        await loadCharacters()
    }
}

