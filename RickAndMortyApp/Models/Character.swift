//
//  Character.swift
//  RickAndMortyApp
//
//  Created for Yassir Take-Home Test
//

import Foundation

struct Character: Identifiable, Codable, Equatable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let origin: Location
    let location: Location
    let image: String
    let episode: [String]
    let url: String
    let created: String
    
    struct Location: Codable, Equatable {
        let name: String
        let url: String
    }
}

struct CharacterResponse: Codable {
    let info: Info
    let results: [Character]
    
    struct Info: Codable {
        let count: Int
        let pages: Int
        let next: String?
        let prev: String?
    }
}

