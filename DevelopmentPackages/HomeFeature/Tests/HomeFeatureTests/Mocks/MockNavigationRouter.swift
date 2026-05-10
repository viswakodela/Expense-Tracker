import CoreNavigation

@MainActor
final class MockNavigationRouter: NavigationRouter {
    private(set) var handledActions: [NavigationAction] = []

    func handle(_ action: NavigationAction) {
        handledActions.append(action)
    }
}
