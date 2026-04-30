//
//  Expense_TrackerApp.swift
//  Expense Tracker
//
//  Created by Viswa Kodela on 2026-04-19.
//

import SwiftUI
import SwiftData
import MobileDesignSystem
import CoreNavigation
import ExpenseTrackerCore
import ExpenseTrackerData

@main
struct Expense_TrackerApp: App {
    private let appRouter = AppRouter()
    private let appDataDependencies: AppDataDependencies
    private let modelContainer: ModelContainer

    init() {
        self.modelContainer = ModelContainerFactory.live
        self.appDataDependencies = .live(container: modelContainer)
    }

    var body: some Scene {
        WindowGroup {
            RootTabBarView()
                .preferredTheme(.defaultTheme)
                .addRouter(appRouter)
                .environment(\.appDataDependencies, AppDataDependencies.live(container: modelContainer))
                .onAppear {
                    #if DEBUG
                    let coreDataPath: String = URL.applicationSupportDirectory.path(percentEncoded: false)
                    print(coreDataPath)
                    #endif
                }
        }
    }
}
