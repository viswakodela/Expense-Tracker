//
//  ExpenseRepository.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-04-28.
//

import Foundation

public protocol RecurringExpenseRepository: Sendable {

    /// Fetch all active recurring templates whose next occurrence is on or before `date`.
    func fetchDueRecurringExpenses(before date: Date) async throws -> [ExpenseDomain]

    /// Advance the `nextOccurrenceDate` of a recurring template after an occurrence has been created.
    func updateNextOccurrence(id: UUID, to nextDate: Date) async throws

    /// Mark a recurring template as inactive so it is no longer processed.
    func deactivateRecurring(id: UUID) async throws
}

public protocol SearchExpenseRepository: Sendable {
    /// Fetch a paginated slice of expenses matching an optional filter and sort order.
    ///
    /// Text matching is intentionally excluded — SwiftData predicates do not support
    /// `localizedCaseInsensitiveContains`. Callers apply text filtering on the returned page.
    ///
    /// - Parameters:
    ///   - filter: DB-level predicate to apply, or `nil` to fetch all expenses.
    ///   - sortOrder: Determines the `SortDescriptor` applied before slicing.
    ///   - fetchLimit: Maximum number of records to return (page size).
    ///   - fetchOffset: Number of records to skip before returning results (page pointer).
    func searchExpenses(
        filter: SearchFilter?,
        sortOrder: SearchSortOrder,
        fetchLimit: Int,
        fetchOffset: Int
    ) async throws -> [ExpenseDomain]
}

public protocol ExpenseRepositoryType: Sendable, RecurringExpenseRepository, SearchExpenseRepository {
    
    /// Fetch all expenses for a given month/year, sorted by the given option.
    func fetchExpenses(month: Int, year: Int, sortOption: ExpenseSortOption, fetchLimit: Int?) async throws -> [ExpenseDomain]

    /// Fetch all the Orphaned expenses from the given Date.
    /// Orphaned - means all the expenses that are not associated with any budget
    func fetchOrphanedExpenses(between startDate: Date, and endDate: Date, sortOption: ExpenseSortOption, fetchLimit: Int?) async throws -> [ExpenseDomain]

    /// Add a new expense — returns the saved domain model
    @discardableResult
    func addExpense(_ expense: ExpenseDomain, month: Int, year: Int) async throws -> ExpenseDomain
    
    /// Update an existing expense
    func updateExpense(_ expense: ExpenseDomain) async throws
    
    /// Delete an expense by id
    func deleteExpense(id: UUID) async throws

    func deleteAllOrphanedExpenses(_ expenses: [ExpenseDomain]) async throws
}
