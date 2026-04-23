//
//  Expense.swift
//  Expense Tracker
//
//  Created by Viswa Kodela on 2026-04-23.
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
