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
            predicate: #Predicate { $0.month == month && $0.year == year }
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

    public func fetchAllMonths(sortOrder: SortOrder) async throws -> [BudgetMonthDomain] {
        let descriptor: FetchDescriptor<BudgetMonthRecord> = .init(
            sortBy: [
                SortDescriptor(\.year, order: sortOrder),
                SortDescriptor(\.month, order: sortOrder)
            ]
        )
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }
    
    public func updateLimit(_ limit: Double?, month: Int, year: Int) async throws {
        var descriptor: FetchDescriptor<BudgetMonthRecord> = .init(
            predicate: #Predicate { $0.month == month && $0.year == year }
        )
        descriptor.fetchLimit = 1
        if let existing = try modelContext.fetch(descriptor).first {
            existing.limit = limit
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
