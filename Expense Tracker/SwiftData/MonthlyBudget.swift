//
//  MonthlyBudget.swift
//  Expense Tracker
//
//  Created by Viswa Kodela on 2026-04-23.
//

import Foundation
import SwiftData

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
