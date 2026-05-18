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
    @Environment(\.appCoordinator) var navigationCoordinator: AppNavigationCoordinator

    var body: some View {
        @Bindable var navigationCoordinator = navigationCoordinator
        TabView(selection: $navigationCoordinator.selectedTab) {
            homeTab
            analyticsTab
            searchTab
                .toolbarRole(.automatic)
        }
        .tint(ThemeProvider(theme).colors.brandColors.active.color)
    }

    private var homeTab: some View {
        @Bindable var navigationCoordinator = navigationCoordinator
        return NavigationStack(path: $navigationCoordinator.homePath) {
            HomeView(activeSheet: $navigationCoordinator.sheet, navigationHandler: navigationCoordinator)
        }
        .tabItem {
            Image(systemName: AppTab.home.icon(isSelected: navigationCoordinator.selectedTab == .home))
            Text(AppTab.home.tabName)
        }
        .tag(AppTab.home)
    }

    private var analyticsTab: some View {
        @Bindable var navigationCoordinator = navigationCoordinator
        return NavigationStack(path: $navigationCoordinator.analyticsPath) {
            AnalyticsView()
        }
        .tabItem {
            Image(systemName: AppTab.analytics.icon(isSelected: navigationCoordinator.selectedTab == .analytics))
            Text(AppTab.analytics.tabName)
        }
        .tag(AppTab.analytics)
    }

    private var searchTab: some View {
        @Bindable var navigationCoordinator = navigationCoordinator
        return NavigationStack(path: $navigationCoordinator.searchPath) {
            SearchView(navigationRouter: navigationCoordinator)
        }
        .tabItem {
            Image(systemName: AppTab.search.icon(isSelected: navigationCoordinator.selectedTab == .search))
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
