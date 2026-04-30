//
//  AppDataDependencies+Ext.swift
//  ExpenseTrackerData
//
//  Created by Viswa Kodela on 2026-04-29.
//

import ExpenseTrackerCore
import SwiftData
import SwiftUI

public extension AppDataDependencies {
    
    /// static func that helps initialize `AppDataDependencies` with concrete repository types.
    static func live(container: ModelContainer) -> AppDataDependencies {
        .init(
            expensesRepository: ExpenseRepository(modelContainer: container),
            budgetMonthRepository: BudgetMonthRepository(modelContainer: container)
        )
    }
    
    #if DEBUG
    static func preview(container: ModelContainer) -> AppDataDependencies {
        .init(
            expensesRepository: ExpenseRepository(modelContainer: container),
            budgetMonthRepository: BudgetMonthRepository(modelContainer: container)
        )
    }
    #endif
}
