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
    @State private var selectedTab: AppTab = .home

    var body: some View {
        @Bindable var appRouter = appRouter

        TabView(selection: $selectedTab) {
            
            NavigationStack(path: $appRouter.homePath) {
                HomeView()
                    .navigationTitle("Home")
            }
            .tabItem {
                Image(systemName: AppTab.home.icon(isSelected: selectedTab == .home))
                Text(AppTab.home.tabName)
            }

            NavigationStack(path: $appRouter.analyticsPath) {
                AnalyticsView()
                    .navigationTitle("Analytics")
                    
            }
            .tabItem {
                Image(systemName: AppTab.analytics.icon(isSelected: selectedTab == .analytics))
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
