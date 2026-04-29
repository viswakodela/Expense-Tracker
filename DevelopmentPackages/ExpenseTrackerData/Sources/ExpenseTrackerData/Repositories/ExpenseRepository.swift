//
//  ExpenseRepository.swift
//  ExpenseTrackerData
//
//  Created by Viswa Kodela on 2026-04-28.
//

import Foundation
import SwiftData
import ExpenseTrackerCore

@MainActor
public final class ExpenseRepository: ExpenseRepositoryType {

    private let modelContext: ModelContext

    public init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    public func fetchExpenses(month: Int, year: Int, order: SortOrder) async throws -> [ExpenseTrackerCore.ExpenseDomain] {
        let descriptor: FetchDescriptor<ExpenseRecord> = FetchDescriptor<ExpenseRecord>(
            predicate: #Predicate { $0.budgetMonth?.month == month && $0.budgetMonth?.year == year },
            sortBy: [SortDescriptor(\ExpenseRecord.date, order: order)]
        )
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }

    @discardableResult
    public func addExpense(_ expense: ExpenseDomain, month: Int, year: Int) async throws -> ExpenseDomain {
        let budgetMonth: BudgetMonthRecord = try fetchOrCreateBudgetMonthRecord(month: month, year: year)
        let record: ExpenseRecord = .init(from: expense)
        budgetMonth.expenses.append(record)
        modelContext.insert(record)
        try modelContext.save()
        return record.toDomain()
    }

    public func updateExpense(_ expense: ExpenseDomain) async throws {
        let descriptor: FetchDescriptor<ExpenseRecord> = .init(predicate: #Predicate { $0.stableID == expense.id })
        guard let record: ExpenseRecord = try modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFount(id: expense.id)
        }
        record.apply(from: expense)
        try modelContext.save()
    }

    public func deleteExpense(id: UUID) async throws {
        let descriptor: FetchDescriptor<ExpenseRecord> = FetchDescriptor(predicate: #Predicate { $0.stableID == id })
        guard let record = try modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFount(id: id)
        }
        modelContext.delete(record)
        try modelContext.save()
    }

    private func fetchOrCreateBudgetMonthRecord(
        month: Int,
        year: Int
    ) throws -> BudgetMonthRecord {
        let descriptor = FetchDescriptor<BudgetMonthRecord>(
            predicate: #Predicate { $0.month == month && $0.year == year }
        )
        if let existing = try modelContext.fetch(descriptor).first {
            return existing
        }
        let newRecord = BudgetMonthRecord(month: month, year: year)
        modelContext.insert(newRecord)
        try modelContext.save()
        return newRecord
    }
}

enum RepositoryError: Error {
    case notFount(id: UUID)
}
