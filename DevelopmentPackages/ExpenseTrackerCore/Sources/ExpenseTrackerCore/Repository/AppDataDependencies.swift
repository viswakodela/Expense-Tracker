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

    // MARK: - Shared instance
    nonisolated(unsafe) private static var _shared: AppDataDependencies?

    /// The single app-wide instance. Crashes with a clear message if accessed before `configure(with:)` is called.
    public static var shared: AppDataDependencies {
        guard let instance = _shared else {
            fatalError("AppDataDependencies.shared accessed before configure(with:) was called. Call AppDataDependencies.configure(with:) in App.init().")
        }
        return instance
    }

    /// Call once from `App.init()` before any view is rendered.
    public static func configure(with instance: AppDataDependencies) {
        _shared = instance
    }
}
