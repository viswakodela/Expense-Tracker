//
//  BudgetMonthRepository.swift
//  ExpenseTrackerData
//
//  Created by Viswa Kodela on 2026-04-29.
//

import SwiftData
import ExpenseTrackerCore
import Foundation

@ModelActor
public actor BudgetMonthRepository: BudgetMonthRepositoryType {

    public func fetchBudgetFor(month: Int, year: Int) async throws -> BudgetMonthDomain? {
        var descriptor: FetchDescriptor<BudgetMonthRecord> = .init(
            predicate: #Predicate { $0.month == month && $0.year == year && $0.limit != nil }
        )
        descriptor.fetchLimit = 1
        if let existing = try modelContext.fetch(descriptor).first {
            return existing.toDomain()
        }
        return nil
    }

    @discardableResult
    public func addBudgetMonth(_ budgetMonthDomain: BudgetMonthDomain) async throws -> BudgetMonthDomain {
        let budgetMonthRecord: BudgetMonthRecord = .init(from: budgetMonthDomain)
        modelContext.insert(budgetMonthRecord)
        try modelContext.save()
        return budgetMonthRecord.toDomain()
    }

    @discardableResult
    public func rollOver(currentMonth oldMonth: BudgetMonthDomain, to newMonth: Int, and year: Int) async throws -> BudgetMonthDomain {
        /// If there is already a budget month available then just return it
        if let availableBudget = try await fetchBudgetFor(month: newMonth, year: year) {
            return availableBudget
        }

        /// If there is not budget month then check if the previous month has Roll over enabled and Roll over amount available.
        /// Then carry over those fields into the next month
        if let monthlyLimit = oldMonth.limit, let rolloverAmount = oldMonth.rolloverAmount, oldMonth.rolloverEnabled {
            let newBudget: BudgetMonthDomain = BudgetMonthDomain(
                month: newMonth,
                year: year,
                limit: monthlyLimit + rolloverAmount,
                rolloverEnabled: oldMonth.rolloverEnabled,
                rolloverAmount: oldMonth.rolloverAmount,
                expenses: oldMonth.expenses
            )
            return try await addBudgetMonth(newBudget)
        }

        /// If there is not budget limit for a given month and year then create one with the same limit from the previous month along with other fields.
        return try await addBudgetMonth(
            .init(
                month: newMonth,
                year: year,
                limit: oldMonth.limit,
                rolloverEnabled: oldMonth.rolloverEnabled,
                rolloverAmount: oldMonth.rolloverAmount,
                expenses: []
            )
        )
    }

    public func fetchAllMonths(sortOrder: SortOrder) async throws -> [BudgetMonthDomain] {
        let descriptor: FetchDescriptor<BudgetMonthRecord> = .init(
            sortBy: [
                SortDescriptor(\.year, order: sortOrder),
                SortDescriptor(\.month, order: sortOrder)
            ]
        )
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }
    
    public func updateBudgetMonth(with budgetMonth: BudgetMonthDomain) async throws {
        let month: Int = budgetMonth.month
        let year: Int = budgetMonth.year
        let newLimit: Double? = budgetMonth.limit
        let isRollOverEnabled: Bool = budgetMonth.rolloverEnabled
        var descriptor: FetchDescriptor<BudgetMonthRecord> = .init(
            predicate: #Predicate { $0.month == month && $0.year == year }
        )
        descriptor.fetchLimit = 1
        if let existing = try modelContext.fetch(descriptor).first {
            existing.limit = newLimit
            existing.month = month
            existing.rolloverEnabled = isRollOverEnabled
            try modelContext.save()
        }
    }

    public func updateRollover(_ enabled: Bool, month: Int, year: Int) async throws {
        var descriptor: FetchDescriptor<BudgetMonthRecord> = .init(
            predicate: #Predicate { $0.month == month && $0.year == year }
        )
        descriptor.fetchLimit = 1
        if let existing = try modelContext.fetch(descriptor).first {
            existing.rolloverEnabled = enabled
            try modelContext.save()
        }
    }
}
