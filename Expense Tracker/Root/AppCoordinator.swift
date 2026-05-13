//
//  AppCoordinator.swift
//  Expense Tracker
//
//  Created by Viswa Kodela on 2026-05-10.
//

import SwiftUI
import CoreNavigation

@MainActor
@Observable
final class AppCoordinator: NavigationRouter {
    var selectedTab: AppTab = .home
    var homePath: [HomeRoutes] = []
    var analyticsPath: [AnalyticsRoutes] = []
    var searchPath: [SearchRoutes] = []
    var sheet: AppSheetRoute?
    var fullSheet: AppFullSheet?

    public init() {}

    public func handle(_ action: NavigationAction) {
        switch action {
        case .push(let route):
            handlePush(route)
        case .pop:
            handlePop()
        case .popToRoot:
            handlerPopToRoot()
        case .sheet(let sheet):
            self.sheet = sheet
        case .fullSheet(let sheet):
            self.fullSheet = sheet
        case .dismiss:
            self.sheet = nil
            self.fullSheet = nil
        }
    }

    private func handlePush(_ route: AppRoute) {
        switch route {
        case .home(let route):
            handleHome(route)
        case .analytics(let route):
            analyticsPath.append(route)
        }
    }

    private func handlePop() {
        switch selectedTab {
        case .home:
            homePath.removeLast()
        case .analytics:
            analyticsPath.removeLast()
        case .search:
            searchPath.removeLast()
        }
    }

    private func handlerPopToRoot() {
        switch selectedTab {
        case .home:
            guard !homePath.isEmpty else { return }
            homePath.removeLast(homePath.count)
        case .analytics:
            guard !analyticsPath.isEmpty else { return }
            analyticsPath.removeLast(analyticsPath.count)
        case .search:
            guard !searchPath.isEmpty else { return }
            searchPath.removeLast(searchPath.count)
        }
    }

    private func handleHome(_ route: HomeRoutes) {
        switch route {
        case .addExpense:
            sheet = .addExpense
        case .monthlyBudget:
            sheet = .monthlyBudget
        }
    }
}

extension EnvironmentValues {
    @Entry var appCoordinator: AppCoordinator = .init()
}

extension View {
    func appCoordinator(_ coordinator: AppCoordinator) -> some View {
        environment(\.appCoordinator, coordinator)
    }
}
