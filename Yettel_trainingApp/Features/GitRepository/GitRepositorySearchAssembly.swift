//
//  GitRepositorySearchAssembly.swift
//  Yettel_trainingApp
//
//  Created by Szabó Patrik on 2026. 04. 18..
//

import Foundation
import Resolver

struct GitRepositorySearchAssembly: Assembly {
    func register(in container: Resolver) {

        // MARK: - Action
        container.register((any GitRepositorySearchAction).self) { container in
            GitRepositorySearchActionImpl(api: container.resolve())
        }

        // MARK: - Screen
        container.register(GitRepositorySearchScreenViewModel.self) { container in
            MainActor.assumeIsolated {
                  GitRepositorySearchScreenViewModel(action: container.resolve())
              }
        }

        container.register(GitRepositorySearchScreen<GitRepositorySearchScreenViewModel>.self) { container in
            GitRepositorySearchScreen(viewModel: container.resolve())
        }

        container.register(GitRepositoryDetailScreenViewModel.self) { (_, args) in
            MainActor.assumeIsolated {
                GitRepositoryDetailScreenViewModel(repository: args())
            }
        }
    }
}
