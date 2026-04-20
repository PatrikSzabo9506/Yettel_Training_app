//
//  GitRepositoryDetailsScreen.swift
//  Yettel_trainingApp
//
//  Created by Patrik Szabo on 2026. 04. 20..
//

import SwiftUI
import Combine

@MainActor
protocol RepositoryDetailsScreenViewModelProtocol: ObservableObject {
    var isLoading: Bool { get }
    var repository: Git.Repository { get }
}

struct RepositoryDetailsScreen<ViewModel: RepositoryDetailsScreenViewModelProtocol>: View {
    @ObservedObject var viewModel: ViewModel
    var body: some View {
        ScrollView {
            VStack(alignment: .center, spacing: .zero) {
                AsyncImage(url: URL(string: viewModel.repository.owner.avatarUrl)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .redacted(reason: .placeholder)
                        .shimmering(true)
                }
                .frame(width: 250, height: 250)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .contentShape(RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .center, spacing: 8) {
                        Text(viewModel.repository.owner.login)
                        .font(.largeTitle)
                        .bold()
                    
                    Card {
                        VStack(alignment: .leading) {
                            Text("Description:")
                                .font(.system(size: 20))
                            Text(viewModel.repository.description ?? "")
                                .font(.footnote)
                            HStack {
                                Text("\(viewModel.repository.stargazersCount)")
                                Image(systemName: "star.fill")
                                    .font(.caption)
                                    .foregroundStyle(.yellow)
                                Spacer()
                                Text("forks: \(viewModel.repository.forksCount)")
                                    .font(.system(size: 15))
                                    .bold()
                            }
                            .padding(.vertical, 8)
                        }
                        .padding(.horizontal, 8)
                    }
                    
                    Card {
                        Text("Dates:")
                            .font(.system(size: 20))
                        Text("Date of creation: \(viewModel.repository.createdAt)")
                            .font(.caption)
                            .bold()
                            .padding(.top, 6)
                        Text("date of last updated: \(viewModel.repository.lastUpdated)")
                            .font(.caption)
                            .bold()
                    }
                    Card {
                        Text("More details:")
                            .bold()
                            .padding(.top, 8)
                        if let url = URL(string: viewModel.repository.url) {
                            Link("\(url.absoluteString)", destination: url)
                                .multilineTextAlignment(.leading)
                        }
                    }
                    
                    
                    
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 16)
                Spacer()
            }
            .padding(16)
        }
    }
}

private struct PlaceHolderView: View {
    var body: some View {
        VStack {
            Image(systemName: "person.circle.fill")
                .resizable()
                .frame(width: 100, height: 100)
                .contentShape(RoundedRectangle(cornerRadius: 16))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .redacted(reason: .placeholder)
                .shimmering(true)
            Card {

            }
            .frame(height: 50)
            .shimmering(true)
            Spacer()
        }
    }
}

private class MockViewModel: RepositoryDetailsScreenViewModelProtocol {
    var isLoading: Bool = true

    var repository: Git.Repository = .init(name: "Test", description: "hello", lastUpdated: "lastUpdated", stars: 15, createdAt: "", stargazersCount: 10, url:"", forksCount: 10, owner: .init(login: "Szabó Patrik", avatarUrl: ""))
}

#Preview {
    RepositoryDetailsScreen(viewModel: MockViewModel())
}

private struct Card<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme: ColorScheme
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            content()
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(colorScheme == .dark ? Color.gray.opacity(0.2) : Color.gray.opacity(0.2))
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
