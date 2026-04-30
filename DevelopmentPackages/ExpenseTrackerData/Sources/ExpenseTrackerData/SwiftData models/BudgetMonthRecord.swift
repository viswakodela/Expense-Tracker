//
//  BudgetMonthRecord.swift
//  ExpenseTrackerData
//
//  Created by Viswa Kodela on 2026-04-28.
//

import Foundation
import SwiftData
import ExpenseTrackerCore

@Model
final class BudgetMonthRecord {
    
    // Composite identity — one record per calendar month
    var month: Int
    var year: Int
    var limit: Double? // nil = budget limit removed
    var rolloverEnabled: Bool
    
    // Cascade delete: removing a month removes all its expenses
    @Relationship(deleteRule: .cascade, inverse: \ExpenseRecord.budgetMonth)
    var expenses: [ExpenseRecord]
    
    init(month: Int, year: Int, limit: Double? = nil, rolloverEnabled: Bool = false) {
        self.month = month
        self.year = year
        self.limit = limit
        self.rolloverEnabled = rolloverEnabled
        self.expenses = []
    }

    init(from domain: BudgetMonthDomain) {
        self.month = domain.month
        self.year = domain.year
        self.limit = domain.limit
        self.rolloverEnabled = domain.rolloverEnabled
        self.expenses = domain.expenses.map { ExpenseRecord(from: $0) }
    }

    // Mapping function to map SwiftData -> Domain model
    func toDomain() -> BudgetMonthDomain {
        BudgetMonthDomain(
            month: month,
            year: year,
            limit: limit,
            rolloverEnabled: rolloverEnabled,
            expenses: expenses.map { $0.toDomain() }
        )
    }
}
