//
//  BudgetMonthRepository.swift
//  ExpenseTrackerData
//
//  Created by Viswa Kodela on 2026-04-29.
//

import SwiftData
import ExpenseTrackerCore
import Foundation

@MainActor
public final class BudgetMonthRepository: BudgetMonthRepositoryType {

    private let modelContext: ModelContext

    public init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    public func fetchOrCreate(month: Int, year: Int) async throws -> BudgetMonthDomain {
        let budgetMonth: BudgetMonthRecord = .init(month: month, year: year)
        var descriptor: FetchDescriptor<BudgetMonthRecord> = .init(
            predicate: #Predicate { $0.month == budgetMonth.month && $0.year == budgetMonth.year }
        )
        descriptor.fetchLimit = 1
        if let existing = try modelContext.fetch(descriptor).first {
            return existing.toDomain()
        }
        modelContext.insert(budgetMonth)
        try modelContext.save()
        return budgetMonth.toDomain()
    }
    
    public func fetchAllMonths(sortOrder: SortOrder) async throws -> [ExpenseTrackerCore.BudgetMonthDomain] {
        let descriptor: FetchDescriptor<BudgetMonthRecord> = .init(
            sortBy: [
                SortDescriptor(\.year, order: sortOrder),
                SortDescriptor(\.month, order: sortOrder)
            ]
        )
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }
    
    public func updateLimit(_ limit: Double?, month: Int, year: Int) async throws {
        
    }
    
    public func updateRollover(_ enabled: Bool, month: Int, year: Int) async throws {
        
    }
}
