//
//  GitRepositoryListScreen.swift
//  Yettel_trainingApp
//
//  Created by Patrik Szabo on 2026. 04. 20..
//

import SwiftUI

@MainActor
protocol GitRepositorySearchScreenViewModelProtocol: ObservableObject {
    var searchText: String { get set }
    var viewState: ViewState { get }
    var loadingElementState: LoadingElementState { get }
    var reachLastPage: Bool { get }
    func handle(event: GitRepositorySearchScreenInput) async
}

enum GitRepositorySearchScreenInput {
    case search
    case getNextPage
    case showDetails(Git.Repository)
}

enum ViewState: Equatable {
    case firstAppear
    case loading
    case repositories([Git.Repository])
    case error(GitRepositoryError)
}

enum LoadingElementState {
    case loading
    case errorHappened
}

enum GitRepositoryError: Error { 
    case noRepositoryFound
}

struct GitRepositorySearchScreen<ViewModel: GitRepositorySearchScreenViewModelProtocol>: View {
    @ObservedObject var viewModel: ViewModel
    @State private var inputText = ""
    @State private var isListEmpty: Bool = true
    var body: some View {
        ZStack(alignment: .top) {
            ScrollViewReader { proxy in
                VStack(spacing: 4) {
                    content()
                    Spacer()
                }
                .padding(.top, 60) // make room for the search bar
            }

            // Search bar floating on top
            searchBarView {
                guard !inputText.isEmpty else { return }
                viewModel.searchText = inputText
                inputText = ""
                Task { await viewModel.handle(event: .search) }
            }
            .padding([.horizontal, .top], 16)
            .background(
                Color(uiColor: .secondarySystemBackground)
                    .opacity(0.9)
                    .blur(radius: 10)
                    .ignoresSafeArea()
                    .frame(height: 80)
                    .offset(y: -10),
                alignment: .top
            )
        }
        .background(Color(uiColor: .secondarySystemBackground))
        .animation(.easeInOut, value: inputText.isEmpty)
    }

    @ViewBuilder
    private func content() -> some View {
        switch viewModel.viewState {
        case .firstAppear:
            emptyListView()
        case .loading:
            loading()
        case .repositories(let repositories):
            repositoriesView(repositories)
        case .error(let gitRepositoryError):
            errorView
        }
    }

    @ViewBuilder
    private var errorView: some View {
        VStack(spacing: 16) {
            Text("Something wrong happened")
                .font(.title2)
                .multilineTextAlignment(.center)
            Image(.sadGithubFace)
                .resizable()
                .scaledToFit()
                .padding(.vertical, 16)
        }
        .padding(16)
    }

    @ViewBuilder
    private func searchBarView(action: @escaping() -> Void) -> some View {
        HStack(spacing: 0) {
            TextField("Find Git repository", text: $inputText)
                .padding(.vertical, 10)
                .padding(.horizontal, 16)
                .disabled(viewModel.viewState == .loading ? true : false)
            Button {
                action()
            } label: {
                Image(systemName: "magnifyingglass")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .padding(10)
                    .foregroundStyle(.primary)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)
        }
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.primary.opacity(0.2), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func repositoriesView(_ repositories: [Git.Repository]) -> some View {
        List {
            Color.clear
                 .frame(height: 0)
                 .id("top")
                 .listRowBackground(Color.clear) // ✅ add this
                 .listRowSeparator(.hidden)
            ForEach(repositories) { repository in
                Button {
                    Task {
                        await viewModel.handle(event: .showDetails(repository))
                    }
                } label: {
                    ListElementView(name: repository.name, description: repository.description, lastUpdated: repository.lastUpdated, stars: repository.stargazersCount)
                }
                .listRowBackground(Color.clear)
                if repositories.last?.id == repository.id && !viewModel.reachLastPage && viewModel.loadingElementState == .loading {
                    ListElementPlaceHolderView()
                        .shimmering(true)
                        .task {
                            await viewModel.handle(event: .getNextPage)
                        }
                } else if repositories.last?.id == repository.id && !viewModel.reachLastPage && viewModel.loadingElementState == .errorHappened {
                    Text("Error happend. Tap here to try again")
                        .onTapGesture {
                            Task {
                                await viewModel.handle(event: .getNextPage)
                            }
                        }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.clear)
    }

    @ViewBuilder
    private func emptyListView() -> some View {
        VStack(spacing: 16) {
            Text("Search with a keyword for repositories")
                .font(.title2)
                .multilineTextAlignment(.center)
            Image(.githubMark)
                .resizable()
                .scaledToFit()
                .padding(.vertical, 16)
        }
        .padding(16)

    }
    
    @ViewBuilder
    private func loading() -> some View {
        ScrollView {
            VStack {
                ForEach(0..<10) { _ in
                    ListElementPlaceHolderView()
                        .shimmering(true)
                }
            }
        }
    }
}

private struct ListElementView: View {
    var name: String
    var description: String?
    var lastUpdated: String
    var stars: Int
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.title3)
                if let description = description {
                    Text(description)
                        .font(.caption)
                }
                HStack {
                    Text("Last updated: \(lastUpdated)")
                        .font(.caption2)
                        .bold()
                    Spacer()
                    HStack {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundStyle(.yellow)
                        Text("\(stars)")
                            .font(.subheadline)
                    }
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.gray.opacity(0.9))
        }
    }
}

private struct ListElementPlaceHolderView: View {
    public var body: some View {
        ListElementView(name: "Placeholder", description:
                            """
                        This view is only need to add a placeholder.\n
                        Please dont remove the redaction from this screen.
                        Thanks
                        """, lastUpdated: "LastUpdated: 2026.12.19.0000", stars: 3)
        .redacted(reason: .placeholder)
        //        .shimmering(true)
    }
}

private class MockViewModel: GitRepositorySearchScreenViewModelProtocol {
    var loadingElementState: LoadingElementState = .loading

    var reachLastPage: Bool = false
    var viewState: ViewState = .loading
    var searchText: String = ""
    func handle(event: GitRepositorySearchScreenInput) async {}

}

#Preview {
    GitRepositorySearchScreen(viewModel: MockViewModel())
}
