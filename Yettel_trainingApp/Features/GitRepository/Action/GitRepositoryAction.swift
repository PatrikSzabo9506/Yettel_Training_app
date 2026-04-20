//
//  GitRepositoryAction.swift
//  Yettel_trainingApp
//
//  Created by Patrik Szabo on 2026. 04. 20..
//

import Foundation
import GitHubNetworking
import Resolver

protocol GitRepositorySearchAction {
    func getRepositorieies(query: String, page: Int, perPage: Int) async throws(GitRepositorySearchError) -> [GitHubRepositoryDTO]
}

final class GitRepositorySearchActionImpl: GitRepositorySearchAction {
    
    // MARK: - Properties
    let api: Networking
    
    // MARK: - Init
    
    init(api: Networking) {
        self.api = api
    }

    func getRepositorieies(query: String, page: Int, perPage: Int = 30) async throws(GitRepositorySearchError) -> [GitHubRepositoryDTO] {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "api.github.com"
        components.path = "/search/repositories"
        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "per_page", value: "\(perPage)")
        ]

        guard let url = components.url else {
            throw .badUrl
        }
        do {
            let repositories: GitHubSearchResponse = try await api.fetch(url: url)
            return repositories.items
        } catch {
            throw GitRepositorySearchError.fetchFailed
        }
    }
}

enum GitRepositorySearchError: Error {
    case badUrl
    case fetchFailed
}

