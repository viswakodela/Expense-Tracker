//
//  ModelContainerFactory.swift
//  ExpenseTrackerData
//
//  Created by Viswa Kodela on 2026-04-28.
//

import SwiftData
import ExpenseTrackerCore

public enum ModelContainerFactory {

    /// Live container — persisted to disk, used in production
    public static let live: ModelContainer = makeContainer(inMemory: false)
    
    /// In-memory container — used in SwiftUI Previews and unit tests
    public static let preview: ModelContainer = makeContainer(inMemory: true)
    
    // ── Private factory ───────────────────────────────────────
    
    private static func makeContainer(inMemory: Bool) -> ModelContainer {
        do {
            let container = try ModelContainer(
                for: schema,
                configurations: ModelConfiguration(isStoredInMemoryOnly: inMemory)
            )
            return container
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
    
    /// All @Model types registered in one place
    static var schema: Schema {
        Schema([
            ExpenseRecord.self,
            BudgetMonthRecord.self
        ])
    }
}
