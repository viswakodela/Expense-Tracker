//
//  Expense_TrackerApp.swift
//  Expense Tracker
//
//  Created by Viswa Kodela on 2026-04-19.
//

import SwiftUI
import SwiftData
import MobileDesignSystem

@main
struct Expense_TrackerApp: App {
    private let sharedModelContainer: ModelContainer
    
    init() {
        let schema = Schema([
            MonthlyBudget.self,
            Expense.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            sharedModelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
    

    var body: some Scene {
        WindowGroup {
            HomeView()
                .preferredTheme(.defaultTheme)
        }
        .modelContainer(sharedModelContainer)
    }
}
