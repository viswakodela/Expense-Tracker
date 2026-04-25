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
                Label(AppTab.home.tabName, systemImage: AppTab.home.selectedTabIcon)
            }

            NavigationStack(path: $appRouter.analyticsPath) {
                AnalyticsView()
                    .navigationTitle("Analytics")
            }
            .tabItem {
                Label(AppTab.analytics.tabName, systemImage: AppTab.analytics.selectedTabIcon)
            }

//            Tab(
//                AppTab.analytics.tabName,
//                systemImage: AppTab.analytics.selectedTabIcon
//            ) {
//                NavigationStack(path: $appRouter.analyticsPath) {
//                    AnalyticsView()
//                        .navigationTitle("Analytics")
//                }
//            }
        }
        .symbolVariant(.none)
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
    
    var selectedTabIcon: String {
        switch self {
        case .home:
            "house"
        case .analytics:
            "chart.pie"
        }
    }
}

#Preview {
    RootTabBarView()
}
