//
//  AppDataDependencies.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-04-29.
//

import SwiftData
import SwiftUI

public struct AppDataDependencies: Sendable {
    public let expensesRepository: any ExpenseRepositoryType
    public let budgetMonthRepository: any BudgetMonthRepositoryType
    
    public init(
        expensesRepository: any ExpenseRepositoryType,
        budgetMonthRepository: any BudgetMonthRepositoryType
    ) {
        self.expensesRepository = expensesRepository
        self.budgetMonthRepository = budgetMonthRepository
    }
}

private struct AppDataDependenciesKey: EnvironmentKey {
    static let defaultValue: AppDataDependencies? = nil
}

public extension EnvironmentValues {
    var appDataDependencies: AppDataDependencies? {
        get { self[AppDataDependenciesKey.self] }
        set { self[AppDataDependenciesKey.self] = newValue }
    }

    var previewAppDataDependencies: AppDataDependencies? {
        get { self[AppDataDependenciesKey.self] }
        set { self[AppDataDependenciesKey.self] = newValue }
    }
}
