//
//  AppTab.swift
//  CoreNavigation
//
//  Created by Viswa Kodela on 2026-04-25.
//

public enum AppTab: Int, Hashable, Sendable {
    case home
    case analytics
    case search
}

public extension AppTab {
    var tabName: String {
        switch self {
        case .home:
            "Home"
        case .analytics:
            "Analytics"
        case .search:
            "Search"
        }
    }

    var selectedIcon: String {
        switch self {
        case .home:
            "house.fill"
        case .analytics:
            "chart.pie.fill"
        case .search:
            "magnifyingglass"
        }
    }

    var icon: String {
        switch self {
        case .home:
            "house"
        case .analytics:
            "chart.pie"
        case .search:
            "magnifyingglass"
        }
    }

    func icon(isSelected: Bool) -> String {
        isSelected ? selectedIcon : icon
    }
}
