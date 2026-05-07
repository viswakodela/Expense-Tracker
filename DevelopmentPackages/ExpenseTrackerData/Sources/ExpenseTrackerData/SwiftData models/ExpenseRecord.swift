//
//  ExpenseRecord.swift
//  ExpenseTrackerData
//
//  Created by Viswa Kodela on 2026-04-28.
//

import Foundation
import SwiftData
import ExpenseTrackerCore

@Model
final class ExpenseRecord {
    
    // Stable identity — must be saved before using as a reference
    var stableID: UUID
    var amount: Double
    var category: String
    var merchantName: String
    var notes: String?
    var date: Date
    
    // Inverse relationship — set by BudgetMonthRecord
    var budgetMonth: BudgetMonthRecord?
    
    init(from domain: ExpenseDomain) {
        self.stableID = domain.id
        self.amount = domain.amount
        self.date = domain.date
        self.category = domain.category.rawValue
        self.merchantName = domain.merchantName
        self.notes = domain.notes
    }
    
    // Map SwiftData -> Domain model
    func toDomain() -> ExpenseDomain {
        ExpenseDomain(
            id: stableID,
            amount: amount,
            date: date,
            category: ExpenseCategory(rawValue: category) ?? .other,
            merchantName: merchantName,
            notes: notes
        )
    }
    
    // Apply updates from Domain
    func apply(from domain: ExpenseDomain) {
        amount = domain.amount
        date = domain.date
        category = domain.category.rawValue
        merchantName = domain.merchantName
        notes = domain.notes
    }
}
