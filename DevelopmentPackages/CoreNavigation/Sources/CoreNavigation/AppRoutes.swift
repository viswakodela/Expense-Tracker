//
//  AppRoutes.swift
//  CoreNavigation
//
//  Created by Viswa Kodela on 2026-05-10.
//


public enum AppRoute: Equatable, Sendable {
    case home(HomeRoutes)
    case analytics(AnalyticsRoutes)
}

public enum HomeRoutes: Hashable, Sendable {
    case addExpense
    case monthlyBudget
}

public enum AnalyticsRoutes: Hashable, Sendable {
    case none
}

public enum SearchRoutes: Hashable, Sendable {
    case none
}

public enum AppSheetRoute: Equatable, Sendable, Identifiable {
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

public enum AppFullSheet: Equatable, Sendable {
    case none
}
