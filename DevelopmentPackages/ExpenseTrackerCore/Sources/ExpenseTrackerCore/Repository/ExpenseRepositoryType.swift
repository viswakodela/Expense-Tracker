//
//  ExpenseRepository.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-04-28.
//

import Foundation

public protocol ExpenseRepositoryType: Sendable {
    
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
