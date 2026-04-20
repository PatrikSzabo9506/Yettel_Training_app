//
//  AppAssembly.swift
//  Yettel_trainingApp
//
//  Created by Patrik Szabo on 2026. 04. 20..
//

import Foundation
import Resolver
import GitHubNetworking

struct AppAssembly: Assembly {
    func register(in container: Resolver) {
        container.register(Networking.self) {
            NetworkingImpl()
        }
    }
    

}
