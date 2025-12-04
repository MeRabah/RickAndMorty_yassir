//
//  CharacterListView.swift
//  RickAndMortyApp
//
//  Created for Yassir Take-Home Test
//

import SwiftUI

struct CharacterListView: View {
    @StateObject private var viewModel = CharacterListViewModel()
    
    var body: some View {
        VStack {
            if viewModel.isLoading && viewModel.characters.isEmpty {
                ProgressView("Loading characters...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = viewModel.errorMessage, viewModel.characters.isEmpty {
                ErrorView(message: errorMessage) {
                    Task {
                        await viewModel.refresh()
                    }
                }
            } else if viewModel.characters.isEmpty {
                EmptyStateView()
            } else {
                characterList
            }
        }
        .navigationTitle("Characters")
        .searchable(text: $viewModel.searchText, prompt: "Search by name")
        .onChange(of: viewModel.searchText) { _, _ in
            viewModel.searchCharacters()
        }
        .task {
            await viewModel.loadCharacters()
        }
        .refreshable {
            await viewModel.refresh()
        }
    }
    
    private var characterList: some View {
        List {
            ForEach(viewModel.characters) { character in
                NavigationLink(destination: CharacterDetailView(character: character)) {
                    CharacterRowView(character: character)
                        .onAppear {
                            viewModel.loadMoreCharactersIfNeeded(currentItem: character)
                        }
                }
            }
            
            if viewModel.isLoading {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                .padding()
            }
        }
    }
}

struct CharacterRowView: View {
    let character: Character
    
    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: character.image)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                ProgressView()
            }
            .frame(width: 60, height: 60)
            .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(character.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(character.species)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct ErrorView: View {
    let message: String
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            
            Text("Error")
                .font(.title2)
                .fontWeight(.bold)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Retry") {
                retryAction()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.3")
                .font(.system(size: 50))
                .foregroundColor(.gray)
            
            Text("No Characters Found")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Try adjusting your search")
                .font(.body)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    NavigationStack {
        CharacterListView()
    }
}

