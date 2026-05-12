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
    @Environment(\.scenePhase) private var scenePhase

    @State private var appCoordinator: AppCoordinator = .init()
    private let appDataDependencies: AppDataDependencies
    private let modelContainer: ModelContainer

    init() {
        modelContainer = ModelContainerFactory.live
        appDataDependencies = .live(container: modelContainer)
    }

    var body: some Scene {
        WindowGroup {
            RootTabBarView()
                .preferredTheme(.defaultTheme)
                .appCoordinator(appCoordinator)
                .environment(\.appDataDependencies, AppDataDependencies.live(container: modelContainer))
            #if DEBUG
                .environment(\.previewAppDataDependencies, AppDataDependencies.preview(container: modelContainer))
                .onAppear {
                    let coreDataPath: String = URL.applicationSupportDirectory.path(percentEncoded: false)
                    print(coreDataPath)
                }
            #endif
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                let service = RecurringExpenseProcessingService(
                    expensesRepo: appDataDependencies.expensesRepository
                )
                Task {
                    await service.processDueExpenses()
                }
            }
        }
    }
}
