//
//  AppRoutes.swift
//  CoreNavigation
//
//  Created by Viswa Kodela on 2026-05-10.
//


public enum AppRoute: Sendable {
    case home(HomeRoutes)
    case analytics(AnalyticsRoutes)
}

public enum HomeRoutes: Hashable, Sendable {
    case home
    case addExpense
    case monthlyBudget
    case none
}

public enum AnalyticsRoutes: Hashable, Sendable {
    case none
}

public enum AppSheetRoute: Sendable, Identifiable {
    public var id: String {
        switch self {
        case .addExpense:
            return "addExpense"
        case .monthlyBudget:
            return "monthlyBudget"
        }
    }

    case addExpense
    case monthlyBudget
}

public enum AppFullSheet: Sendable {
    case none
}

public enum NavigationAction: Sendable {
    case push(AppRoute)
    case pop
    case popToRoot
    case sheet(AppSheetRoute)
    case fullSheet(AppFullSheet)
    case dismiss
}
