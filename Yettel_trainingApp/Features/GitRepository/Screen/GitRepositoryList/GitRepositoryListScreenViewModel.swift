//
//  GitRepositoryListScreenViewModel.swift
//  Yettel_trainingApp
//
//  Created by Patrik Szabo on 2026. 04. 20..
//

import Foundation
import Combine
import Resolver

enum GitRepositorySearchScreenResult {
    case detailsRequested(Git.Repository)
}

@MainActor
final class GitRepositorySearchScreenViewModel: ScreenViewModel<GitRepositorySearchScreenResult>, GitRepositorySearchScreenViewModelProtocol {

    @Published private(set) var reachLastPage: Bool = false
    @Published private(set) var viewState: ViewState = .firstAppear
    @Published private(set) var loadingElementState: LoadingElementState = .loading

    let action: GitRepositorySearchAction

    private var repositories: [Git.Repository] = []
    private var page: Int = 1

    private var elementCountPerPage: Int = 50

    var searchText: String = ""

    init(action: GitRepositorySearchAction) {
        self.action = action
    }

    func handle(event: GitRepositorySearchScreenInput) async {
        switch event {
        case .search:
            viewState = .loading
            page = 1
            await getRepositories()
        case .getNextPage:
            loadingElementState = .loading
                await getRepositories()
        case .showDetails(let repository):
            send(.detailsRequested(repository))

        }
    }

    private func getRepositories() async {
        do {
            let newRepositories = try await action.getRepositorieies(query: searchText, page: page, perPage: elementCountPerPage).map({ dto in
                mapRepositories(dto)
            })
            reachLastPage = newRepositories.count < elementCountPerPage
            if page == 1 {
                repositories = newRepositories
            } else {
                repositories += newRepositories
            }
            viewState = .repositories(repositories)
            page += 1
        } catch {
            if page == 1 {
                viewState = .error(GitRepositoryError.noRepositoryFound)
            } else {
                loadingElementState = .errorHappened
            }
        }
    }

    private func mapRepositories(_ repo: GitHubRepositoryDTO) -> Git.Repository {
        return .init(
            name: repo.name,
            description: repo.description,
            lastUpdated: repo.updatedAt.formattedDate(),
            stars: repo.stargazersCount,
            createdAt: repo.createdAt.formattedDate(),
            stargazersCount: repo.stargazersCount,
            url: repo.htmlUrl,
            forksCount: repo.forksCount,
            owner: .init(
                login: repo.owner.login,
                avatarUrl: repo.owner.avatarUrl))
    }
}
