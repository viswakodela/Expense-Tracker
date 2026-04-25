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
                    .navigationTitle("Home")
            }
            .tabItem {
                Label(AppTab.home.tabName,
                      systemImage: appRouter.selectedTab == .home ? "house.fill" : "house")
            }

            NavigationStack(path: $appRouter.analyticsPath) {
                AnalyticsView()
                    .navigationTitle("Analytics")
                    
            }
            .tabItem {
                Label(AppTab.analytics.tabName,
                      systemImage: appRouter.selectedTab == .analytics ? "chart.pie.fill" : "chart.pie")
            }
        }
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
}

#Preview {
    RootTabBarView()
}
