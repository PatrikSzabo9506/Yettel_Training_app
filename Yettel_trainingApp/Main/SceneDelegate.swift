//
//  SceneDelegate.swift
//  Yettel_trainingApp
//
//  Created by Patrik Szabo on 2026. 04. 20..
//

import UIKit
import Resolver

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    var coordinator: GitRepositorySearchCoordinator?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        // Register global dependencies
        AppAssembly().register(in: .root)

        let navigationController = UINavigationController()
        coordinator = GitRepositorySearchCoordinator(navigationController: navigationController)
        coordinator?.start()

        window = UIWindow(windowScene: windowScene)
        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()
    }
}
