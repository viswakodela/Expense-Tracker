//
//  Item.swift
//  Expense Tracker
//
//  Created by Viswa Kodela on 2026-04-19.
//

import Foundation
import SwiftData

@Model
final class Expense {
    var amount: Decimal?
    var date: Date?
    var categotry: String?
    var notes: String?
    var expenseDescription: String?
    
    // Inverse relationship (set automatically when assigned to a Budget)
    var associatedBudget: MonthlyBudget?
    
    init(amount: Decimal?, expenseDescription: String?, date: Date? = .now, categotry: String?, notes: String?) {
        self.amount = amount
        self.expenseDescription = expenseDescription
        self.date = date
        self.categotry = categotry
        self.notes = notes
    }
}

@Model
final class MonthlyBudget {
    var amount: Decimal?
    var currency: String?
    var date: Date?
    
    @Relationship(deleteRule: .cascade, inverse: \Expense.associatedBudget)
    var expense: [Expense]?
    
    init(amount: Decimal? = nil, currency: String? = nil, date: Date? = .now) {
        self.amount = amount
        self.currency = currency
        self.date = date
    }
}
