//
//  GitRepositoryDTO.swift
//  Yettel_trainingApp
//
//  Created by Patrik Szabo on 2026. 04. 20..
//

import Foundation

struct GitHubSearchResponse: Decodable {
    let items: [GitHubRepositoryDTO]
}

struct GitHubRepositoryDTO: Decodable {
    let name: String
    let nodeId: String
    let fullName: String
    let updatedAt: String
    let description: String?
    let stargazersCount: Int
    let htmlUrl: String
    let forksCount: Int
    let createdAt: String
    let owner: Owner

    struct Owner: Decodable {
        let login: String
        let avatarUrl: String
    }
}
