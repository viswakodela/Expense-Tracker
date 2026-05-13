//
//  ContentView.swift
//  Expense Tracker
//
//  Created by Viswa Kodela on 2026-04-19.
//

import SwiftUI
import SwiftData
import MobileDesignSystem
import CoreNavigation
import HomeFeature
import AnalyticsFeature
import SearchFeature
import ExpenseTrackerCore

struct RootTabBarView: View {

    @Environment(\.preferredTheme) var theme: Theme
    @Environment(\.appCoordinator) var appCoordinator: AppCoordinator

    var body: some View {
        @Bindable var appCoordinator = appCoordinator
        TabView(selection: $appCoordinator.selectedTab) {
            homeTab
            analyticsTab
            searchTab
                .toolbarRole(.automatic)
        }
        .tint(ThemeProvider(theme).colors.brandColors.active.color)
    }

    private var homeTab: some View {
        @Bindable var appCoordinator = appCoordinator
        return NavigationStack(path: $appCoordinator.homePath) {
            HomeView(activeSheet: $appCoordinator.sheet, navigationHandler: appCoordinator)
        }
        .tabItem {
            Image(systemName: AppTab.home.icon(isSelected: appCoordinator.selectedTab == .home))
            Text(AppTab.home.tabName)
        }
        .tag(AppTab.home)
    }

    private var analyticsTab: some View {
        @Bindable var appCoordinator = appCoordinator
        return NavigationStack(path: $appCoordinator.analyticsPath) {
            AnalyticsView()
        }
        .tabItem {
            Image(systemName: AppTab.analytics.icon(isSelected: appCoordinator.selectedTab == .analytics))
            Text(AppTab.analytics.tabName)
        }
        .tag(AppTab.analytics)
    }

    private var searchTab: some View {
        @Bindable var appCoordinator = appCoordinator
        return NavigationStack(path: $appCoordinator.searchPath) {
            SearchView()
        }
        .tabItem {
            Image(systemName: AppTab.search.icon(isSelected: appCoordinator.selectedTab == .search))
            Text(AppTab.search.tabName)
        }
        .tag(AppTab.search)
    }
}

#if DEBUG
import ExpenseTrackerData
import ExpenseTrackerCore
#Preview {
    let container = ModelContainerFactory.preview
    RootTabBarView()
        .appCoordinator(.init())
}
#endif
