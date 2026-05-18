//
//  AppDataDependencies+Ext.swift
//  ExpenseTrackerData
//
//  Created by Viswa Kodela on 2026-04-29.
//

import ExpenseTrackerCore
import SwiftData
import SwiftUI

public extension AppDependencies {

    static func live(container: ModelContainer) -> AppDependencies {
        .init(
            expensesRepository: ExpenseRepository(modelContainer: container),
            budgetMonthRepository: BudgetMonthRepository(modelContainer: container)
        )
    }

    #if DEBUG
    static func preview(container: ModelContainer) -> AppDependencies {
        .init(
            expensesRepository: PreviewMockExpenseRepository(hasExpenses: true),
            budgetMonthRepository: PreviewMockBudgetMonthRepository(hasBudgetMonth: true)
        )
    }
    #endif
}

#if DEBUG

actor PreviewMockExpenseRepository: ExpenseRepositoryType {

    private var expenses: [ExpenseDomain] = .onTrackMockExpenses
    private let hasExpenses: Bool

    init(hasExpenses: Bool = true) {
        self.hasExpenses = hasExpenses
    }

    func fetchExpenses(month: Int, year: Int, sortOption: ExpenseSortOption, fetchLimit: Int?) async throws -> [ExpenseDomain] {
        expenses
    }

    func fetchOrphanedExpenses(between startDate: Date, and endDate: Date, sortOption: ExpenseSortOption, fetchLimit: Int?) async throws -> [ExpenseDomain] {
        hasExpenses ? expenses : []
    }

    func addExpense(_ expense: ExpenseDomain, month: Int, year: Int) async throws -> ExpenseDomain {
        expenses.last!
    }

    func updateExpense(_ expense: ExpenseDomain) async throws {}

    func deleteExpense(id: UUID) async throws {}

    func deleteAllOrphanedExpenses(_ expenses: [ExpenseDomain]) async throws {}

    func fetchDueRecurringExpenses(before date: Date) async throws -> [ExpenseDomain] { [] }

    func updateNextOccurrence(id: UUID, to nextDate: Date) async throws {}

    func deactivateRecurring(id: UUID) async throws {}

    func searchExpenses(filter: ExpenseTrackerCore.SearchFilter?, sortOrder: ExpenseTrackerCore.SearchSortOrder, fetchLimit: Int, fetchOffset: Int) async throws -> [ExpenseTrackerCore.ExpenseDomain] {
        []
    }

}

actor PreviewMockBudgetMonthRepository: BudgetMonthRepositoryType {

    private var budgetMonth: BudgetMonthDomain = .createMockBudgetMonth(month: 5, year: 2026, limit: 2000)
    private let hasBudgetMonth: Bool

    init(hasBudgetMonth: Bool = true) {
        self.hasBudgetMonth = hasBudgetMonth
    }

    func addBudgetMonth(_ budgetMonthDomain: BudgetMonthDomain) async throws -> BudgetMonthDomain {
        budgetMonthDomain
    }

    func fetchBudgetFor(month: Int, year: Int) async throws -> BudgetMonthDomain? {
        hasBudgetMonth ? budgetMonth : nil
    }

    func fetchAllMonths(sortOrder: SortOrder) async throws -> [BudgetMonthDomain] {
        hasBudgetMonth ? [budgetMonth] : []
    }

    func rollOver(currentMonth oldMonth: BudgetMonthDomain, to newMonth: Int, and year: Int) async throws -> BudgetMonthDomain {
        budgetMonth
    }

    func updateBudgetMonth(with budgetMonth: BudgetMonthDomain) async throws {}

    func updateRollover(_ enabled: Bool, month: Int, year: Int) async throws {}
}

#endif
