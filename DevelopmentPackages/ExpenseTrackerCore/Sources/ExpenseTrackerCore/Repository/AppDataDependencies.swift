//
//  AppDataDependencies.swift
//  ExpenseTrackerData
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

private struct AppDependenciesKey: EnvironmentKey {
    static let defaultValue: AppDataDependencies? = nil
}

public extension EnvironmentValues {
    var appDependencies: AppDataDependencies? {
        get { self[AppDependenciesKey.self] }
        set { self[AppDependenciesKey.self] = newValue }
    }
}
