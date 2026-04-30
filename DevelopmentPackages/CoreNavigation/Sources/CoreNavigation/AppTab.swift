//
//  AppTab.swift
//  CoreNavigation
//
//  Created by Viswa Kodela on 2026-04-25.
//

public enum AppTab: Int, Hashable, Sendable {
    case home
    case analytics
}

public extension AppTab {
    var tabName: String {
        switch self {
        case .home:
            "Home"
        case .analytics:
            "Analytics"
        }
    }

    var selectedIcon: String {
        switch self {
        case .home:
            "house.fill"
        case .analytics:
            "chart.pie.fill"
        }
    }

    var icon: String {
        switch self {
        case .home:
            "house"
        case .analytics:
            "chart.pie"
        }
    }

    func icon(isSelected: Bool) -> String {
        isSelected ? selectedIcon : icon
    }
}
