import Testing
import Foundation
@testable import Yettel_trainingApp

// MARK: - Mock

final class MockGitRepositorySearchAction: GitRepositorySearchAction {
    private let result: [GitHubRepositoryDTO]
    private let shouldFail: Bool
    var delay: UInt64 = 1_000_000_000  // nanoseconds  Just to imitate async call

    init(result: [GitHubRepositoryDTO] = [.mockRepo], shouldFail: Bool = false) {
        self.result = result
        self.shouldFail = shouldFail
    }

    func getRepositorieies(query: String, page: Int, perPage: Int) async throws(GitRepositorySearchError) -> [GitHubRepositoryDTO] {
        if delay > 0 { try? await Task.sleep(nanoseconds: delay) }
        if shouldFail { throw .fetchFailed }
        return result
    }
}

private extension GitHubRepositoryDTO {
    static var mockRepo: GitHubRepositoryDTO {
        GitHubRepositoryDTO(
            name: "Repo",
            nodeId: "1",
            fullName: "test/Repo",
            updatedAt: "2025-01-01T10:00:00Z",
            description: nil,
            stargazersCount: 10,
            htmlUrl: "url",
            forksCount: 2,
            createdAt: "2024-01-01T10:00:00Z",
            owner: .init(login: "me", avatarUrl: "avatar")
        )
    }
}

// MARK: - Tests

@MainActor
@Suite(.serialized)
struct GitRepositorySearchViewModelTests {
    // MARK: - Search
    @Test
    func search_success() async {
        //GIVEN
        let viewModel = GitRepositorySearchScreenViewModel(action: MockGitRepositorySearchAction())
        viewModel.searchText = "Test"
        
        //WHEN
        await viewModel.handle(event: .search)
        
        //THEN
        switch viewModel.viewState {
        case .repositories(let repos):
            #expect(repos.count == 1)
            #expect(repos.first?.name == "Repo")
        default:
            Issue.record("Wrong state: \(viewModel.viewState)")
        }
    }

    @Test
    func search_setsLoadingState() async {
        // GIVEN
        let viewModel = GitRepositorySearchScreenViewModel(action: MockGitRepositorySearchAction())
        viewModel.searchText = "Test"
        // WHEN
        let task = Task { await viewModel.handle(event: .search) }
        
        // THEN
        #expect(viewModel.viewState == .loading)
        await task.value
    }

    @Test
    func search_failure_setsErrorState() async {
        // GIVEN
        let viewModel = GitRepositorySearchScreenViewModel(action: MockGitRepositorySearchAction(shouldFail: true))
        viewModel.searchText = "Test"
        
        // WHEN
        await viewModel.handle(event: .search)

        //THEN
        switch viewModel.viewState {
        case .error(let error):
            #expect(error == .noRepositoryFound)
        default:
            Issue.record("Expected error state, got: \(viewModel.viewState)")
        }
    }

    @Test
    func search_resetsRepositories_onNewSearch() async {
        // GIVEN
        let viewModel = GitRepositorySearchScreenViewModel(action: MockGitRepositorySearchAction())

        // WHEN
        viewModel.searchText = "First"
        await viewModel.handle(event: .search)

        viewModel.searchText = "Second"
        await viewModel.handle(event: .search)

        // THEN
        switch viewModel.viewState {
        case .repositories(let repos):
            #expect(repos.count == 1) // not accumulated
        default:
            Issue.record("Wrong state: \(viewModel.viewState)")
        }
    }

    @Test
    func search_reachLastPage_true_whenResultsLessThanPerPage() async {
        let viewModel = GitRepositorySearchScreenViewModel(action: MockGitRepositorySearchAction())
        viewModel.searchText = "Test"
        await viewModel.handle(event: .search)

        #expect(viewModel.reachLastPage == true)
    }

    @Test
    func search_reachLastPage_false_whenFullPageReturned() async {
        let fullPage = Array(repeating: GitHubRepositoryDTO.mockRepo, count: 50)
        let viewModel = GitRepositorySearchScreenViewModel(action: MockGitRepositorySearchAction(result: fullPage))
        viewModel.searchText = "Test"
        await viewModel.handle(event: .search)

        #expect(viewModel.reachLastPage == false)
    }

    // MARK: - Next Page

    @Test
    func nextPage_success_appendsRepositories() async {
        let viewModel = GitRepositorySearchScreenViewModel(action: MockGitRepositorySearchAction())
        viewModel.searchText = "Test"

        await viewModel.handle(event: .search)
        await viewModel.handle(event: .getNextPage)

        switch viewModel.viewState {
        case .repositories(let repos):
            #expect(repos.count == 2)
        default:
            Issue.record("Wrong state: \(viewModel.viewState)")
        }
    }
    
    @Test
    func nextPage_doesNotOverwriteExistingRepositories_onFailure() async {
        let viewModel = GitRepositorySearchScreenViewModel(action: MockGitRepositorySearchAction())
        viewModel.searchText = "Test"
        await viewModel.handle(event: .search)

        let failingViewModel = GitRepositorySearchScreenViewModel(action: MockGitRepositorySearchAction(shouldFail: true))
        await failingViewModel.handle(event: .getNextPage)

        switch viewModel.viewState {
        case .repositories(let repos):
            #expect(repos.count == 1)
        default:
            Issue.record("Wrong state: \(viewModel.viewState)")
        }
    }
}
