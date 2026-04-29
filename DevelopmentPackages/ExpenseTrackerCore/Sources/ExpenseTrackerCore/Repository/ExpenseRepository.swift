//
//  ExpenseRepository.swift
//  ExpenseTrackerCore
//
//  Created by Viswa Kodela on 2026-04-28.
//

import Foundation

public protocol ExpenseRepository: Sendable {
    
    /// Fetch all expenses for a given month/year
    func fetchExpenses(month: Int, year: Int) async throws -> [ExpenseDomain]
    
    /// Add a new expense — returns the saved domain model
    @discardableResult
    func addExpense(_ expense: ExpenseDomain, month: Int, year: Int) async throws -> ExpenseDomain
    
    /// Update an existing expense
    func updateExpense(_ expense: ExpenseDomain) async throws
    
    /// Delete an expense by id
    func deleteExpense(id: UUID) async throws
}
