//
//  GitRepositoryCoordinator.swift
//  Yettel_trainingApp
//
//  Created by Patrik Szabo on 2026. 04. 20..
//

import Foundation
import SwiftUI
import Resolver
import Combine

@MainActor
class GitRepositorySearchCoordinator: Coordinator {

    var childCoordinators: [any Coordinator] = []
    let navigationController: UINavigationController
    let container: Resolver

    init(navigationController: UINavigationController, parentContainer: Resolver = .root) {
         self.navigationController = navigationController
         self.container = Resolver(child: parentContainer)
         GitRepositorySearchAssembly().register(in: container)
     }

    func start() {
        let title = "Git Repository Searcher"
        let screen: GitRepositorySearchScreen<GitRepositorySearchScreenViewModel> = container.resolve()

        Task {
            for await event in screen.viewModel.events {
                switch event {
                case .detailsRequested(let repository):
                    showDetailsScreen(details: repository)
                }
            }
        }

        let host = UIHostingController( rootView: screen)
        host.title = title
        host.navigationItem.largeTitleDisplayMode = .never
        navigationController.viewControllers = [host]
        navigationController.navigationBar.topItem?.backButtonTitle = ""
        navigationController.viewControllers = [host]
    }

    private func showDetailsScreen(details: Git.Repository) {
        let title = details.name
        let viewModel: GitRepositoryDetailScreenViewModel = container.resolve(args: details)

          let screen = RepositoryDetailsScreen(viewModel: viewModel)


        let host = UIHostingController( rootView: screen)
        host.title = title
        host.navigationItem.largeTitleDisplayMode = .never
        navigationController.pushViewController(host, animated: true)
    }

}
