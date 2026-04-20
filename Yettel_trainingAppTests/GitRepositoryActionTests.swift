import Testing
import Foundation
import GitHubNetworking
@testable import Yettel_trainingApp

@Suite("GitRepositorySearchAction Tests")
struct ActionTests {

    let networking: MockNetworking
    let sut: GitRepositorySearchActionImpl

    init() {
        networking = MockNetworking()
        sut = GitRepositorySearchActionImpl(api: networking)
    }

    @Test
    func fetch_success() async throws {
        // GIVEN
        networking.result = GitHubSearchResponse(items: [.mockRepo])

        // WHEN
        let result = try await sut.getRepositorieies(query: "swift", page: 1)

        // THEN
        #expect(result.count == 1)
        #expect(result.first?.name == "Repo")
    }

    @Test
    func fetch_failure_throwsFetchFailed() async {
        // GIVEN
        networking.error = URLError(.badServerResponse)

        // THEN
        await #expect(throws: GitRepositorySearchError.fetchFailed) {
            try await sut.getRepositorieies(query: "swift", page: 1)
        }
    }

    @Test(arguments: ["swift", "ios", "xcode"])
    func fetch_withDifferentQueries_success(query: String) async throws {
        // GIVEN
        networking.result = GitHubSearchResponse(items: [.mockRepo])

        // WHEN
        let result = try await sut.getRepositorieies(query: query, page: 1)

        // THEN
        #expect(result.count == 1)
    }

    @Test(arguments: [1, 2, 3])
    func fetch_withDifferentPages(page: Int) async throws {
        // GIVEN
        networking.result = GitHubSearchResponse(items: [.mockRepo])

        // WHEN
        let result = try await sut.getRepositorieies(query: "swift", page: page)

        // THEN
        #expect(!result.isEmpty)
    }
}

// MARK: - Mocks

final class MockNetworking: Networking {
    var result: Any?
    var error: Error?

    func fetch<T: Decodable>(url: URL) async throws -> T {
        if let error { throw error }
        guard let result = result as? T else {
            fatalError("MockNetworking: wrong type")
        }
        return result
    }
}

private extension GitHubRepositoryDTO {
    static var mockRepo: GitHubRepositoryDTO {
        GitHubRepositoryDTO(
            name: "Repo",
            nodeId: "1",
            fullName: "test/Repo",
            updatedAt: "2025",
            description: nil,
            stargazersCount: 10,
            htmlUrl: "url",
            forksCount: 2,
            createdAt: "2024",
            owner: .init(login: "me", avatarUrl: "avatar")
        )
    }
}
