//
//  GitRepository.swift
//  Yettel_trainingApp
//
//  Created by Patrik Szabo on 2026. 04. 20..
//

import Foundation

enum Git {
    struct Repository: Equatable, Identifiable {
        let id = UUID()
        let name: String
        let description: String?
        let lastUpdated: String
        let stars: Int
        let createdAt: String
        let stargazersCount: Int
        let url: String
        let forksCount: Int
        let owner: Owner
        struct Owner: Decodable, Equatable {
            let login: String
            let avatarUrl: String
        }
    }
}
