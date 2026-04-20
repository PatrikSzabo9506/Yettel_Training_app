//
//  GitRepositoryDetailsScreen.swift
//  Yettel_trainingApp
//
//  Created by Patrik Szabo on 2026. 04. 20..
//

import Foundation
import Combine

@MainActor
final class GitRepositoryDetailScreenViewModel: RepositoryDetailsScreenViewModelProtocol {

    @Published private(set) var isLoading: Bool = true
    @Published var repository: Git.Repository

    init(repository: Git.Repository) {
        self.repository = repository
    }
}
