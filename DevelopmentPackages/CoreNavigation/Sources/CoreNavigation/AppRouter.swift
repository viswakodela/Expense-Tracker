//
//  File.swift
//  CoreNavigation
//
//  Created by Viswa Kodela on 2026-04-25.
//

import SwiftUI

@Observable
public class AppRouter {
    private var homePath: [HomeRoutes] = []
    private var analyticsPath: [AnalyticsRoutes] = []

    var selectedTab: AppTab = .home

    public init() {}

    func pushTo(route: HomeRoutes) {
        homePath.append(route)
    }

    func pushTo(route: AnalyticsRoutes) {
        analyticsPath.append(route)
    }

    func popToRoot(on tab: AppTab) {
        switch tab {
        case .home:
            guard !homePath.isEmpty else {
                return
            }
            homePath.removeLast(homePath.count)
        case .analytics:
            guard !analyticsPath.isEmpty else {
                return
            }
            analyticsPath.removeLast(analyticsPath.count)
        }
    }

    func pop(on tab: AppTab) {
        switch tab {
        case .home:
            homePath.removeLast()
        case .analytics:
            analyticsPath.removeLast()
        }
    }
}

extension EnvironmentValues {
    @Entry var appRouter: AppRouter = .init()
}
