//
//  ContentView.swift
//  Expense Tracker
//
//  Created by Viswa Kodela on 2026-04-19.
//

import SwiftUI
import MobileDesignSystem
import CoreNavigation
import HomeFeature
import AnalyticsFeature

struct RootTabBarView: View {

    @Environment(\.preferredTheme) var theme: Theme
    @Environment(\.appRouter) var appRouter: AppRouter

    var body: some View {
        @Bindable var appRouter = appRouter

        TabView(selection: $appRouter.selectedTab) {
            
            NavigationStack(path: $appRouter.homePath) {
                HomeView()
            }
            .tabItem {
                Image(systemName: AppTab.home.icon(isSelected: appRouter.selectedTab == .home))
                Text(AppTab.home.tabName)
            }

            NavigationStack(path: $appRouter.analyticsPath) {
                AnalyticsView()
                    
            }
            .tabItem {
                Image(systemName: AppTab.analytics.icon(isSelected: appRouter.selectedTab == .analytics))
                Text(AppTab.analytics.tabName)
                      
            }
        }
        .tint(ThemeProvider(theme).colors.brandColors.active.color)
    }
}

extension AppTab {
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

#Preview {
    RootTabBarView()
}
