# Yettel Training App

A GitHub repository search application built with SwiftUI, demonstrating modern iOS architecture patterns.

---

## Architecture

### Coordinator Pattern

Navigation is managed by **Coordinators**, keeping `View` and `ViewModel` completely decoupled from navigation logic.

Each coordinator:
- Owns its own DI container scoped to its lifetime
- Manages child coordinators and cleans them up on deallocation
- Listens to ViewModel events via `AsyncStream` and reacts with navigation

```
AppDelegate / SceneDelegate
    └── MainCoordinator
            └── DetailsCoordinator
```

```swift
class MainCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    let navigationController: UINavigationController

    func start() {
        let screen: GitRepositorySearchScreen<GitRepositorySearchScreenViewModel> = container.resolve()
        // listen to events and navigate
    }

    private func showDetailsScreen(details: Git.Repository) {
        let coordinator = DetailsCoordinator(
            navigationController: navigationController,
            repository: details,
            parentContainer: container
        )
        addChild(coordinator)
        coordinator.start()
    }
}
```

---

### Dependency Injection — Resolver + Constructor Injection

The project uses [Resolver](https://github.com/hmlongco/Resolver) for DI with a **scoped container per coordinator**.

#### Container Hierarchy

```
Resolver.root                        → Global services (Networking)
    └── MainCoordinator.container    → Search screen dependencies
            └── DetailsCoordinator.container → Detail screen dependencies
```

#### Assemblies

Each coordinator registers its dependencies in a dedicated **Assembly** file, keeping registration logic separate from navigation logic:

```swift
// AppAssembly.swift — global, lives for the entire app lifetime
struct AppAssembly: Assembly {
    func register(in container: Resolver) {
        container.register(Networking.self) {
            NetworkingImpl()
        }
    }
}

// GitRepositorySearchAssembly.swift — scoped to MainCoordinator
struct GitRepositorySearchAssembly: Assembly {
    func register(in container: Resolver) {
        container.register(GitRepositorySearchAction.self) { container in
            GitRepositorySearchActionImpl(networking: container.resolve())
        }
        container.register(GitRepositorySearchScreenViewModel.self) { container in
            GitRepositorySearchScreenViewModel(action: container.resolve())
        }
    }
}
```

#### Constructor Injection

Dependencies are passed via `init` rather than `@Injected` property wrappers, making code easier to test and dependencies explicit:

```swift
// ✅ Constructor injection
final class GitRepositorySearchScreenViewModel: ObservableObject {
    private let action: GitRepositorySearchAction

    init(action: GitRepositorySearchAction) {
        self.action = action
    }
}

// ✅ Also used in Action layer
final class GitRepositorySearchActionImpl: GitRepositorySearchAction {
    private let networking: Networking

    init(networking: Networking) {
        self.networking = networking
    }
}
```

---

## SPM — Local Package

Networking infrastructure is extracted into a local Swift Package `GitHubNetworking`:

```
GitHubNetworking (SPM)
    ├── Networking.swift       (protocol)
    ├── NetworkingImpl.swift   (URLSession implementation)
    └── NetworkError.swift     (errors)

Yettel_trainingApp
    └── Uses Networking protocol — never imports URLSession directly
```

---

## Testing

Tests are written using **Swift Testing** framework.

- **Action Tests** — test the network layer using `MockNetworking`
- **ViewModel Tests** — test business logic using `MockGitRepositorySearchAction`
- No DI container needed in tests — constructor injection makes mocking straightforward

```swift
// ActionTests
init() {
    networking = MockNetworking()
    sut = GitRepositorySearchActionImpl(networking: networking)
}

// ViewModelTests
init() {
    sut = GitRepositorySearchScreenViewModel(action: MockGitRepositorySearchAction())
}
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| UI | SwiftUI |
| Navigation | Coordinator Pattern |
| Dependency Injection | Resolver |
| Networking | URLSession via SPM |
| Testing | Swift Testing |
| Async | Swift Concurrency (async/await) |
